import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sensorHistory = ref.watch(sensorHistoryProvider);

    List<FlSpot> tempSpots = [];
    List<FlSpot> moistureSpots = [];
    List<FlSpot> humiditySpots = [];

    for (int i = 0; i < sensorHistory.length; i++) {
      final data = sensorHistory[i];
      tempSpots.add(FlSpot(i.toDouble(), data.temperature));
      moistureSpots.add(FlSpot(i.toDouble(), data.moisture));
      humiditySpots.add(FlSpot(i.toDouble(), data.humidity));
    }

    if (sensorHistory.isEmpty) {
      tempSpots = [const FlSpot(0, 0), const FlSpot(1, 0)];
      moistureSpots = [const FlSpot(0, 0), const FlSpot(1, 0)];
      humiditySpots = [const FlSpot(0, 0), const FlSpot(1, 0)];
    } else if (tempSpots.length == 1) {
      tempSpots.add(FlSpot(1, tempSpots.first.y));
      moistureSpots.add(FlSpot(1, moistureSpots.first.y));
      humiditySpots.add(FlSpot(1, humiditySpots.first.y));
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(
          'ANALYTICS',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.primaryGreen,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading:
            false, // Hidden back button if inside bottom nav
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 140.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildChartCard(
              context,
              title: "LIVE TEMPERATURE TRENDS",
              spots: tempSpots,
              maxY: 50,
              color: Colors.orange,
              gradientColor: Colors.orangeAccent.withOpacity(0.2),
            ),
            const SizedBox(height: 32),
            _buildChartCard(
              context,
              title: "LIVE MOISTURE TRENDS",
              spots: moistureSpots,
              maxY: 100,
              color: AppTheme.primaryGreen,
              gradientColor: const Color(0xFFC3D2C5).withOpacity(0.8),
            ),
            const SizedBox(height: 32),
            _buildChartCard(
              context,
              title: "LIVE HUMIDITY TRENDS",
              spots: humiditySpots,
              maxY: 100,
              color: Colors.lightBlue,
              gradientColor: Colors.lightBlueAccent.withOpacity(0.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(
    BuildContext context, {
    required String title,
    required List<FlSpot> spots,
    required double maxY,
    required Color color,
    required Color gradientColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F1),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.only(top: 24),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 5,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.black12,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  );
                },
              ),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: 24, // Assuming 25 points maximum
              minY: 0,
              maxY: maxY,
              lineTouchData: const LineTouchData(enabled: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: color,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        gradientColor,
                        const Color(0x00FFFFFF), // transparent
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
