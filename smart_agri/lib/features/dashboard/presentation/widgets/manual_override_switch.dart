import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/dashboard_provider.dart';

class ManualOverrideSwitch extends ConsumerWidget {
  const ManualOverrideSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pumpStatusAsync = ref.watch(pumpStatusStreamProvider);
    final isPumpOn = pumpStatusAsync.value ?? false;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isPumpOn
          ? AppTheme.primaryGreen.withValues(alpha: 0.1)
          : AppTheme.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Water Pump',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  isPumpOn ? 'Status: Flowing' : 'Status: Idle',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isPumpOn
                        ? AppTheme.primaryGreen
                        : AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Transform.scale(
              scale: 1.5,
              child: Switch(
                value: isPumpOn,
                onChanged: (val) {
                  ref.read(sensorServiceProvider).setPumpState(val);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
