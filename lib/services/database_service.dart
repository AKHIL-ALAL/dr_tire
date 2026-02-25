import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tire_data.dart';

class DatabaseService {
  FirebaseFirestore? _db;

  DatabaseService() {
    try {
      _db = FirebaseFirestore.instance;
    } catch (e) {
       print("DatabaseService (Demo Mode): Firestore not available. $e");
    }
  }

  // Collection reference
  CollectionReference? get _tireCollection => _db?.collection('tire_telemetry');

  // Save current telemetry
  Future<void> storeTireData(String userId, double pressure, double temperature, String position) async {
    if (_tireCollection == null) return;
    try {
      await _tireCollection!.add({
        'user_id': userId,
        'pressure': pressure,
        'temperature': temperature,
        'position': position,
        'status': _calculateStatus(pressure),
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error saving telemetry: $e");
    }
  }

  String _calculateStatus(double pressure) {
      if (pressure < 25 || pressure > 45) return 'danger';
      if (pressure < 28 || pressure > 40) return 'warning';
      return 'safe';
  }

  // Deprecated: Old method
  Future<void> saveTelemetry(TireData data) async {
    if (_tireCollection == null) return;
    try {
      await _tireCollection!.add({
        'pressure': data.pressure,
        'temperature': data.temperature,
        'battery': data.batteryLevel,
        'status': data.status.name,
        'timestamp': FieldValue.serverTimestamp(),
        'device_id': 'sensor_01', // Hardcoded for single user demo
      });
    } catch (e) {
      print("Error saving telemetry: $e");
    }
  }

  // Stream of latest data (for remote monitoring)
  Stream<List<TireData>> getTelemetryHistory() {
    if (_tireCollection == null) return const Stream.empty();
    
    return _tireCollection!
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Parse Status
        TireStatus status = TireStatus.safe;
        if (data['status'] == 'warning') status = TireStatus.warning;
        if (data['status'] == 'danger') status = TireStatus.danger;

        return TireData(
          pressure: (data['pressure'] as num).toDouble(),
          temperature: (data['temperature'] as num).toDouble(),
          batteryLevel: (data['battery'] as num).toDouble(),
          status: status,
          timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
    });
  }
}
