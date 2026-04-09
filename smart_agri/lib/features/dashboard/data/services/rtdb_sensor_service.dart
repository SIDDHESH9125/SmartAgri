import 'package:firebase_database/firebase_database.dart';
import '../../domain/models/sensor_data.dart';

class RtdbSensorService {
  final DatabaseReference _sensorRef = FirebaseDatabase.instance.ref();

  Stream<SensorData> getSensorStream() {
    return _sensorRef.onValue
        .map((event) {
          final data = event.snapshot.value;

          if (data == null || data is! Map) {
            return SensorData.empty();
          }

          // Safe cast dynamic map coming from Firebase Realtime Database
          final map = Map<String, dynamic>.from(data);

          return SensorData(
            temperature: (map['temperature'] ?? 0.0).toDouble(),
            humidity: (map['humidity'] ?? 0.0).toDouble(),
            moisture: (map['moisture'] ?? 0.0).toDouble(),
            status: (map['activity'] == true) ? 'Online' : 'Offline',
            timestamp: DateTime.now(), // Realtime fetch time
          );
        })
        .handleError((error) {
          return SensorData.empty().copyWith(status: 'Offline');
        });
  }

  Stream<bool> getPumpStream() {
    return _sensorRef.child('pump').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is bool) return value;
      if (value is int) return value == 1;
      return false;
    });
  }

  Future<void> setPumpState(bool isOn) async {
    await _sensorRef.child('pump').set(isOn);
  }
}
