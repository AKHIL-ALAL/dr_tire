import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'database_service.dart';

enum BleConnectionState { disconnected, scanning, connecting, connected }

class BleRealtimeService extends ChangeNotifier {
  BleConnectionState _scanState = BleConnectionState.disconnected;
  List<ScanResult> _scanResults = [];
  
  // Dual Device Management
  final Map<String, BluetoothDevice?> _connectedDevices = {
    'front': null,
    'rear': null,
  };
  
  // Data State
  double _frontPressure = 0.0;
  double _frontTemp = 0.0;
  String _frontRawData = "No data yet";
  
  double _rearPressure = 0.0;
  double _rearTemp = 0.0;
  String _rearRawData = "No data yet";

  // Selected slot for connection flow
  String? _targetSlot; // 'front' or 'rear'

  // Getters
  BleConnectionState get connectionState => _scanState;
  List<ScanResult> get scanResults => _scanResults;
  
  double get frontPressure => _frontPressure;
  double get frontTemp => _frontTemp;
  String get frontRawData => _frontRawData;
  
  double get rearPressure => _rearPressure;
  double get rearTemp => _rearTemp;
  String get rearRawData => _rearRawData;

  bool get isFrontConnected => _connectedDevices['front'] != null;
  bool get isRearConnected => _connectedDevices['rear'] != null;
  String? get targetSlot => _targetSlot;

  BleRealtimeService() {
    FlutterBluePlus.scanResults.listen((results) {
      _scanResults = results;
      notifyListeners();
    });

    FlutterBluePlus.adapterState.listen((state) {
      if (state == BluetoothAdapterState.off) {
        _scanState = BleConnectionState.disconnected;
        _connectedDevices['front'] = null;
        _connectedDevices['rear'] = null;
        notifyListeners();
      }
    });
  }

  void setTargetSlot(String slot) {
    _targetSlot = slot;
    notifyListeners();
  }

  Future<void> startScanning() async {
    if (FlutterBluePlus.isScanningNow) return;
    try {
      _scanState = BleConnectionState.scanning;
      _scanResults = [];
      notifyListeners();
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } catch (e) {
      debugPrint("Scan Error: $e");
      _scanState = BleConnectionState.disconnected;
      notifyListeners();
    }
  }
  
  Future<void> stopScanning() async {
    await FlutterBluePlus.stopScan();
    if (_scanState == BleConnectionState.scanning) {
        _scanState = BleConnectionState.disconnected;
        notifyListeners();
    }
  }

  Future<bool> connectToDevice(BluetoothDevice device) async {
    if (_targetSlot == null) {
      debugPrint("No target slot selected");
      return false;
    }

    await stopScanning(); // Ensure scanning is stopped

    try {
      await device.connect();
      _connectedDevices[_targetSlot!] = device;
      
      notifyListeners();

      // Listen to disconnection
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
            _disconnectCleanup(device);
        }
      });

      bool isValidSensor = await _discoverServices(device, _targetSlot!);
      
      if (!isValidSensor) {
          debugPrint("Device ${device.platformName} is not a valid sensor. Disconnecting.");
          disconnect(_targetSlot!); // Disconnect if invalid
          return false;
      }
      
      return true;

    } catch (e) {
      debugPrint("Connection Error: $e");
      return false;
    }
  }

  Future<void> disconnect(String slot) async {
     final device = _connectedDevices[slot];
     if (device != null) {
       await device.disconnect();
       _connectedDevices[slot] = null;
       notifyListeners();
     }
  }

  void _disconnectCleanup(BluetoothDevice device) {
      if (_connectedDevices['front'] == device) _connectedDevices['front'] = null;
      if (_connectedDevices['rear'] == device) _connectedDevices['rear'] = null;
      notifyListeners();
  }

  Future<bool> _discoverServices(BluetoothDevice device, String slot) async {
    List<BluetoothService> services = await device.discoverServices();
    
    for (var service in services) {
        for (var characteristic in service.characteristics) {
            if (characteristic.properties.notify || characteristic.properties.indicate) {
                await characteristic.setNotifyValue(true);
                characteristic.onValueReceived.listen((value) {
                    _parseData(value, slot);
                });
                return true; // Found valid characteristic
            }
        }
    }
    return false; // No valid characteristic found
  }

  // Services
  final DatabaseService _db = DatabaseService();

  void _parseData(List<int> data, String slot) {
      if (data.isEmpty) return;
      
      double pressure = 0.0;
      double temp = 0.0;
      String rawDataStr = data.map((e) => e.toRadixString(16).padLeft(2, '0')).join(' ');

      try {
          // Standard BLE TPMS Algorithm parsing (Example)
          // Tries to parse standard 16-bit little-endian
          if (data.length >= 4) {
              int rawPressure = data[0] | (data[1] << 8);
              int rawTemp = data[2] | (data[3] << 8);
              
              // Depending on sensor, pressure might be kPa * 10 or * 100.
              // Assuming kPa * 100, and converting to PSI (1 kPa = 0.145038 PSI)
              double p = (rawPressure / 100.0) * 0.145038;
              double t = (rawTemp / 100.0);
              
              // Sanity check to fallback to simple byte approach if values are extreme.
              if (p > 150 || p <= 0) {
                 pressure = data[0].toDouble();
              } else {
                 pressure = p;
              }
              
              if (t > 150 || t < -40) {
                 temp = data[1].toDouble();
              } else {
                 temp = t;
              }
          } else if (data.length >= 2) {
             pressure = data[0].toDouble();
             temp = data[1].toDouble();
          } else {
             pressure = data[0].toDouble();
             temp = 25.0; // default
          }

          if (slot == 'front') {
            _frontPressure = pressure;
            _frontTemp = temp;
            _frontRawData = rawDataStr;
          } else {
            _rearPressure = pressure;
            _rearTemp = temp;
            _rearRawData = rawDataStr;
          }
          notifyListeners();
          
          // Save to DB (Throttled)
          _trySaveToDatabase(slot, pressure, temp);
      } catch (e) {
          debugPrint("Parse error: $e");
      }
  }

  void _trySaveToDatabase(String slot, double pressure, double temp) {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
          _db.storeTireData(userId, pressure, temp, slot);
          debugPrint("Saved $slot tire data to DB: $pressure PSI");
      }
  }
}
