class SensorData {
  final double moisture;
  final double temperature;
  final double humidity;
  final String status;
  final DateTime timestamp;

  SensorData({
    required this.moisture,
    required this.temperature,
    required this.humidity,
    required this.status,
    required this.timestamp,
  });

  factory SensorData.empty() {
    return SensorData(
      moisture: 0.0,
      temperature: 0.0,
      humidity: 0.0,
      status: 'Unknown',
      timestamp: DateTime.now(),
    );
  }

  SensorData copyWith({
    double? moisture,
    double? temperature,
    double? humidity,
    String? status,
    DateTime? timestamp,
  }) {
    return SensorData(
      moisture: moisture ?? this.moisture,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
