import 'dart:async';
import 'dart:math';

import '../../domain/models/sensor_data.dart';

class MockSensorService {
  final _random = Random();

  Stream<SensorData> getSensorStream() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 3));

      // Generate realistic dummy data
      double temp = 22.0 + _random.nextDouble() * 10; // 22°C to 32°C
      double hum = 40.0 + _random.nextDouble() * 30; // 40% to 70%
      double moisture = 20.0 + _random.nextDouble() * 60; // 20% to 80%

      // Mock AI Prediction logc
      String status = 'Status: Optimal';
      if (moisture < 30.0) {
        status = 'Alert: Needs Water';
      }

      yield SensorData(
        moisture: double.parse(moisture.toStringAsFixed(1)),
        temperature: double.parse(temp.toStringAsFixed(1)),
        humidity: double.parse(hum.toStringAsFixed(1)),
        status: status,
        timestamp: DateTime.now(),
      );
    }
  }
}
