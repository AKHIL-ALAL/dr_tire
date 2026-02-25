enum TireStatus { safe, warning, danger }

class TireData {
  final double pressure; // PSI
  final double temperature; // Celsius
  final double batteryLevel; // Percentage
  final TireStatus status;
  final DateTime timestamp;

  TireData({
    required this.pressure,
    required this.temperature,
    required this.batteryLevel,
    required this.status,
    required this.timestamp,
  });

  factory TireData.initial() {
    return TireData(
      pressure: 32.0,
      temperature: 25.0,
      batteryLevel: 100.0,
      status: TireStatus.safe,
      timestamp: DateTime.now(),
    );
  }
}
