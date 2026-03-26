import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone database
    tz.initializeTimeZones();

    // Initialize local notifications
    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    // Initialize Android Alarm Manager
    await AndroidAlarmManager.initialize();

    _isInitialized = true;
  }

  Future<void> scheduleAlarm({
    required String id,
    required String time,
    required List<String> days,
    required String label,
  }) async {
    final now = DateTime.now();
    final timeParts = time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    // Schedule for each selected day
    for (final day in days) {
      final dayIndex = int.parse(day);
      var scheduledDate = _nextOccurrence(dayIndex, hour, minute);
      
      // Create unique ID for each day's alarm
      final uniqueId = '${id}_$dayIndex'.hashCode;

      // Schedule notification
      await _notifications.zonedSchedule(
        uniqueId,
        'Alarm',
        label.isNotEmpty ? label : 'Time to wake up!',
        tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'alarm_channel',
            'Alarms',
            channelDescription: 'Alarm notifications',
            importance: Importance.max,
            priority: Priority.high,
            sound: RawResourceAndroidNotificationSound('alarm_sound'),
            playSound: true,
            enableVibration: true,
            fullScreenIntent: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: 'alarm_sound.aiff',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: id,
      );

      // For Android, also set system alarm
      await AndroidAlarmManager.periodic(
        const Duration(days: 7), // Weekly repeat
        uniqueId,
        _alarmCallback,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
        startAt: scheduledDate,
      );
    }
  }

  Future<void> cancelAlarm(String id, List<String> days) async {
    for (final day in days) {
      final uniqueId = '${id}_$day'.hashCode;
      await _notifications.cancel(uniqueId);
      await AndroidAlarmManager.cancel(uniqueId);
    }
  }

  DateTime _nextOccurrence(int dayIndex, int hour, int minute) {
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Adjust to next occurrence of the day
    while (scheduledDate.weekday != dayIndex || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  @pragma('vm:entry-point')
  static Future<void> _alarmCallback(int id) async {
    // This method is called when the alarm goes off
    debugPrint('Alarm fired: $id');
    // You can add custom alarm behavior here
  }
} 