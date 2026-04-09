import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/sensor_data.dart';
import '../../data/services/rtdb_sensor_service.dart';

// Provider for the Sensor Service
final sensorServiceProvider = Provider<RtdbSensorService>((ref) {
  return RtdbSensorService();
});

// StreamProvider that listens to the sensor stream
final sensorStreamProvider = StreamProvider<SensorData>((ref) {
  final service = ref.watch(sensorServiceProvider);
  return service.getSensorStream();
});

final pumpStatusStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(sensorServiceProvider);
  return service.getPumpStream();
});

class SensorHistoryNotifier extends Notifier<List<SensorData>> {
  final int maxItems = 25; // Store 25 recent data points

  @override
  List<SensorData> build() {
    // Listen to the live stream and accumulate historical values in memory
    ref.listen<AsyncValue<SensorData>>(sensorStreamProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        final incomingValue = next.value!;

        var currentList = [...state, incomingValue];
        if (currentList.length > maxItems) {
          currentList.removeAt(0); // Slide window
        }
        state = currentList;
      }
    });

    // Seed the initial value if we already have one from the continuous stream
    final currentStreamState = ref.read(sensorStreamProvider);
    if (currentStreamState.hasValue && currentStreamState.value != null) {
      final val = currentStreamState.value!;
      // Duplicate it twice so fl_chart has two points to draw a flat line immediately
      return [val, val];
    }

    return []; // Return initial empty state
  }
}

final sensorHistoryProvider =
    NotifierProvider<SensorHistoryNotifier, List<SensorData>>(() {
      return SensorHistoryNotifier();
    });
