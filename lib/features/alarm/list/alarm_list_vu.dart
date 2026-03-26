import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../theme/app_theme.dart';
import 'alarm_list_vm.dart';

class AlarmListVu extends StatelessWidget {
  final AlarmListVm viewModel;

  const AlarmListVu({
    super.key,
    required this.viewModel,
  });

  String _formatDays(List<dynamic> days) {
    try {
      debugPrint('Formatting days: $days');
      final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
      return days
        .where((day) => day != null)
        .map((day) {
          final index = int.tryParse(day.toString());
          return index != null && index >= 0 && index < 7 ? dayNames[index] : '';
        })
        .where((name) => name.isNotEmpty)
        .join(', ');
    } catch (e) {
      debugPrint('Error formatting days: $e');
      return '';
    }
  }

  Widget _buildAlarmCard(BuildContext context, Map<String, dynamic> alarm) {
    debugPrint('Building alarm card with data: $alarm');
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: alarm['isActive'] == true ? AppTheme.primaryGreen : AppTheme.inactiveGrey,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: alarm['isActive'] == true
              ? AppTheme.primaryGreen.withOpacity(0.3)
              : Colors.black.withOpacity(0.1),
            offset: const Offset(0, 4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alarm['time'] ?? '',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: alarm['isActive'] == true ? AppTheme.white : AppTheme.textDark,
                    ),
                  ),
                  Text(
                    _formatDays(alarm['days'] ?? []),
                    style: TextStyle(
                      fontSize: 14,
                      color: alarm['isActive'] == true ? AppTheme.white.withOpacity(0.8) : AppTheme.textDark.withOpacity(0.8),
                    ),
                  ),
                  if (alarm['label']?.isNotEmpty ?? false)
                    Text(
                      alarm['label'] ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: alarm['isActive'] == true ? AppTheme.white.withOpacity(0.7) : AppTheme.textDark.withOpacity(0.7),
                      ),
                    ),
                ],
              ),
            ),
            Switch(
              value: alarm['isActive'] == true,
              onChanged: (value) {
                debugPrint('Toggle switch pressed: ${alarm['id']} -> $value');
                debugPrint('Current alarm data: $alarm');
                context.read<AlarmListVm>().toggleAlarm(alarm['id'], value);
              },
              activeColor: AppTheme.white,
              activeTrackColor: AppTheme.primaryGreen.withOpacity(0.5),
              inactiveThumbColor: AppTheme.textDark,
              inactiveTrackColor: AppTheme.inactiveGrey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlarmListVm>(
      builder: (context, vm, child) {
        debugPrint('Building AlarmListVu with ${vm.alarms.length} alarms');
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : vm.alarms.isEmpty
                      ? const Center(child: Text('No alarms set'))
                      : ListView(
                          children: [
                            const SizedBox(height: 16),
                            ...vm.alarms.map((alarm) => _buildAlarmCard(context, alarm)),
                          ],
                        ),
                ),
                // Bottom Navigation Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        onPressed: () => vm.onHomePressed(context),
                        icon: Icon(Icons.access_time, color: AppTheme.inactiveGrey),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pushNamed(context, '/set_alarm'),
                        icon: Icon(Icons.add_circle_outline, color: AppTheme.primaryGreen),
                      ),
                      IconButton(
                        onPressed: vm.onSettingsPressed,
                        icon: Icon(Icons.settings, color: AppTheme.inactiveGrey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
} 