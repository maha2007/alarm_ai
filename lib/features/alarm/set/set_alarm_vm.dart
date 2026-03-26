import 'package:flutter/material.dart';

class SetAlarmVm extends ChangeNotifier {
  TimeOfDay _selectedTime = TimeOfDay.now();
  List<bool> _selectedDays = List.generate(7, (_) => false);
  String _label = '';

  TimeOfDay get selectedTime => _selectedTime;
  List<bool> get selectedDays => _selectedDays;
  String get label => _label;

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void toggleDay(int index) {
    _selectedDays[index] = !_selectedDays[index];
    notifyListeners();
  }

  void setLabel(String label) {
    _label = label;
    notifyListeners();
  }

  bool get isValid {
    return _selectedDays.any((day) => day);
  }

  void saveAlarm(BuildContext context) {
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one day'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Just navigate back without saving
    Navigator.pop(context);
  }

  void onBackPressed(BuildContext context) {
    Navigator.pop(context);
  }
} 