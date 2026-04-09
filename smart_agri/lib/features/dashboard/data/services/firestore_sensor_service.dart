import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/sensor_data.dart';

class FirestoreSensorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Assuming data is continuously pushed to nodes/esp32_device/telemetry
  Stream<SensorData> getSensorStream() {
    return _firestore.collection('nodes').doc('esp32_device').snapshots().map((
      snapshot,
    ) {
      if (!snapshot.exists || snapshot.data() == null) {
        return SensorData.empty();
      }

      final data = snapshot.data()!;
      return SensorData(
        moisture: (data['moisture'] ?? 0.0).toDouble(),
        temperature: (data['temperature'] ?? 0.0).toDouble(),
        humidity: (data['humidity'] ?? 0.0).toDouble(),
        status: data['status'] ?? 'Unknown',
        timestamp: data['lastUpdated'] != null
            ? (data['lastUpdated'] as Timestamp).toDate()
            : DateTime.now(),
      );
    });
  }
}
