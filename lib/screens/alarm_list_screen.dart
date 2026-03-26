import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AlarmListScreen extends StatelessWidget {
  const AlarmListScreen({super.key});

  Widget _buildAlarmCard({
    required bool isActive,
    required String time,
    required String days,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryGreen : AppTheme.inactiveGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppTheme.white : AppTheme.textDark,
                  ),
                ),
                Text(
                  days,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive ? AppTheme.white.withOpacity(0.8) : AppTheme.textDark.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            Switch(
              value: isActive,
              onChanged: (value) {},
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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 16),
                  _buildAlarmCard(
                    isActive: true,
                    time: '5:00 AM',
                    days: 'Sun, Wed, Sat',
                  ),
                  _buildAlarmCard(
                    isActive: false,
                    time: '5:00 AM',
                    days: 'Sun, Wed, Sat',
                  ),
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
                  Icon(Icons.access_time, color: AppTheme.inactiveGrey),
                  Icon(Icons.calendar_today, color: AppTheme.primaryGreen),
                  Icon(Icons.settings, color: AppTheme.inactiveGrey),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 