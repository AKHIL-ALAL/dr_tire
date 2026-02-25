import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

// Represents the state of the BLE device
enum DeviceConnectionState { disconnected, connecting, connected }

class BleService extends ChangeNotifier {
  DeviceConnectionState _connectionState = DeviceConnectionState.disconnected;
  double _pressure = 32.0; // PSI
  double _temperature = 28.0; // Celsius
  Timer? _simulationTimer;

  // Getters
  DeviceConnectionState get connectionState => _connectionState;
  double get pressure => _pressure;
  double get temperature => _temperature;

  // Simulate Scanning and Connection
  Future<void> connectToDevice() async {
    _connectionState = DeviceConnectionState.connecting;
    notifyListeners();

    // Fake delay for "scanning"
    await Future.delayed(const Duration(seconds: 3));

    _connectionState = DeviceConnectionState.connected;
    notifyListeners();
    
    _startDataSimulation();
  }

  void disconnect() {
    _simulationTimer?.cancel();
    _connectionState = DeviceConnectionState.disconnected;
    _pressure = 0.0;
    notifyListeners();
  }

  // Simulate Sensor Data Updates
  void _startDataSimulation() {
    _pressure = 32.0;
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      // Small random fluctuation to look "alive"
      // Occasionally introduce a "leak" logic if needed, but for now just fluctuate 32-34
      double fluctuation = (Random().nextDouble() * 0.4) - 0.2; 
      _pressure = (_pressure + fluctuation).clamp(0.0, 50.0);
      notifyListeners();
    });
  }
  
  // Method to manually set pressure for testing "Emergency" screens
  void debugSetPressure(double value) {
    _pressure = value;
    notifyListeners();
  }
}
