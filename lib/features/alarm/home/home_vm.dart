import 'package:flutter/material.dart';

class HomeVm extends ChangeNotifier {
  final BuildContext context;

  HomeVm(this.context);

  void onSetAlarmPressed() {
    Navigator.pushNamed(context, '/set_alarm');
  }

  void onAlarmListPressed() {
    Navigator.pushNamed(context, '/alarm_list');
  }

  void onSettingsPressed() {
    // TODO: Implement settings navigation
  }
}