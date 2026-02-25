import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tire_data.dart';

class SimulationService extends ChangeNotifier {
  final _streamController = StreamController<TireData>.broadcast();
  Stream<TireData> get tireDataStream => _streamController.stream;

  TireData _currentData = TireData.initial();
  TireData get currentData => _currentData;

  Timer? _simulationTimer;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Simulation Parameters
  final double _targetPressure = 32.0; // Ideal PSI
  double _simulatedPressure = 32.0;
  final Random _random = Random();

  void startScanning() async {
    // Simulate connection delay
    await Future.delayed(const Duration(seconds: 3));
    _isConnected = true;
    notifyListeners();
    _startDataSimulation();
  }

  void _startDataSimulation() {
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!_isConnected) return;

      // Simulate slight pressure fluctuation (natural driving)
      // Occasional "event" triggers can be added later
      
      // Random walk for pressure
      double change = (_random.nextDouble() - 0.5) * 0.2;
      _simulatedPressure += change;
      
      // Clamp values
      if (_simulatedPressure > 40) _simulatedPressure = 40;
      if (_simulatedPressure < 20) _simulatedPressure = 20;

      // Determine Status
      TireStatus status = TireStatus.safe;
      if (_simulatedPressure < 28 || _simulatedPressure > 36) {
        status = TireStatus.warning;
      }
      if (_simulatedPressure < 24 || _simulatedPressure > 38) {
        status = TireStatus.danger;
      }

      _currentData = TireData(
        pressure: double.parse(_simulatedPressure.toStringAsFixed(1)),
        temperature: 25.0 + (_random.nextDouble() * 5), // Random temp 25-30
        batteryLevel: 98.0,
        status: status,
        timestamp: DateTime.now(),
      );

      _streamController.add(_currentData);
      notifyListeners();
    });
  }

  // Debug: Force a rapid pressure drop simulation
  void triggerEmergency() {
    _simulatedPressure = 20.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _streamController.close();
    super.dispose();
  }
}
