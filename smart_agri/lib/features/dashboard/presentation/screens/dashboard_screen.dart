import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/fcm_service.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/status_card.dart';
import '../widgets/telemetry_card.dart';
import '../widgets/manual_override_switch.dart';
import '../widgets/custom_bottom_nav.dart';
import 'analytics_screen.dart';
import 'maps_screen.dart';
import 'settings_screen.dart';
import '../../../chatbot/presentation/screens/chat_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FCMService().initialize(context, uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sensorStream = ref.watch(sensorStreamProvider);

    final dashboardBody = Column(
      children: [
        // Custom App Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'SMARTAGRI',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, size: 28),
                color: AppTheme.primaryGreen,
                onPressed: () {},
              ),
            ],
          ),
        ),

        // Sensor Data Content
        Expanded(
          child: sensorStream.when(
            data: (sensorData) {
              return RefreshIndicator(
                onRefresh: () async {},
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: 24.0,
                    right: 24.0,
                    bottom: 140.0,
                  ), // Padding for bottom nav
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StatusCard(status: sensorData.status),
                      const SizedBox(height: 32),

                      // Telemetry Horizontal List
                      SizedBox(
                        height: 160,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          children: [
                            TelemetryCard(
                              title: 'Temp',
                              value: sensorData.temperature.toStringAsFixed(0),
                              unit: '°C',
                              icon: Icons.thermostat,
                              highlightColor: Colors.orange,
                            ),
                            const SizedBox(width: 16),
                            TelemetryCard(
                              title: 'Moisture',
                              value: sensorData.moisture.toStringAsFixed(0),
                              unit: '%',
                              icon: Icons.water_drop,
                              highlightColor: Colors.blueAccent,
                              progress:
                                  sensorData.moisture /
                                  100, // Show progress bar
                            ),
                            const SizedBox(width: 16),
                            TelemetryCard(
                              title: 'Humidity',
                              value: sensorData.humidity.toStringAsFixed(0),
                              unit: '%',
                              icon: Icons.cloud,
                              highlightColor: Colors.lightBlueAccent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      const ManualOverrideSwitch(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            ),
            error: (error, stack) =>
                Center(child: Text('Error loading sensor data: $error')),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: [
                dashboardBody, // index 0
                const AnalyticsScreen(), // index 1
                const ChatScreen(), // index 2
                const MapsScreen(), // index 3
                const SettingsScreen(), // index 4
              ],
            ),

            // Bottom Nav
            Align(
              alignment: Alignment.bottomCenter,
              child: CustomBottomNav(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
