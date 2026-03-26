import 'package:flutter/material.dart';
import '../../../services/database_service.dart';

class AlarmListVm extends ChangeNotifier {
  final _databaseService = DatabaseService();
  List<Map<String, dynamic>> _alarms = [];
  bool _isLoading = true;

  List<Map<String, dynamic>> get alarms => _alarms;
  bool get isLoading => _isLoading;

  AlarmListVm() {
    _initializeDatabase();
    _subscribeToAlarms();
  }

  Future<void> _initializeDatabase() async {
    try {
      await _databaseService.initialize();
      await debugPrintDatabase();
    } catch (e) {
      debugPrint('Error initializing database: $e');
    }
  }

  void _subscribeToAlarms() {
    _databaseService.alarmsStream().listen(
      (alarms) {
        debugPrint('AlarmListVm: Received updated alarms: $alarms');
        _alarms = alarms;
        _isLoading = false;
        notifyListeners();
        debugPrintDatabase();
      },
      onError: (error) {
        debugPrint('Error loading alarms: $error');
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> toggleAlarm(String id, bool value) async {
    debugPrint('AlarmListVm: Toggling alarm $id to $value');
    try {
      await _databaseService.toggleAlarmActive(id, value);
      await debugPrintDatabase();
    } catch (e) {
      debugPrint('Error toggling alarm: $e');
    }
  }

  Future<void> debugPrintDatabase() async {
    debugPrint('==========================================');
    debugPrint('DATABASE CONTENTS');
    debugPrint('==========================================');
    final alarms = await _databaseService.getAlarms();
    debugPrint('Number of alarms: ${alarms.length}');
    for (var alarm in alarms) {
      debugPrint('-------------------');
      debugPrint('ID: ${alarm['id']}');
      debugPrint('Time: ${alarm['time']}');
      debugPrint('Days: ${alarm['days']}');
      debugPrint('Label: ${alarm['label']}');
      debugPrint('Active: ${alarm['isActive']}');
      debugPrint('Created At: ${DateTime.fromMillisecondsSinceEpoch(alarm['createdAt'] as int)}');
    }
    debugPrint('==========================================');
  }

  void onHomePressed(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/');
  }

  void onSettingsPressed() {
    // TODO: Implement settings navigation
  }

  Future<void> addAlarm(Map<String, dynamic> alarm) async {
    try {
      await _databaseService.insertAlarm(alarm);
    } catch (e) {
      debugPrint('Error adding alarm: $e');
    }
  }

  Future<void> removeAlarm(String id) async {
    try {
      await _databaseService.deleteAlarm(id);
    } catch (e) {
      debugPrint('Error removing alarm: $e');
    }
  }

  Future<void> updateAlarm(String id, Map<String, dynamic> updates) async {
    try {
      await _databaseService.updateAlarm(id, updates);
    } catch (e) {
      debugPrint('Error updating alarm: $e');
    }
  }

  @override
  void dispose() {
    _databaseService.dispose();
    super.dispose();
  }
}