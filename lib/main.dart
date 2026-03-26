import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'features/alarm/home/home_vu.dart';
import 'features/alarm/home/home_vm.dart';
import 'features/alarm/list/alarm_list_vu.dart';
import 'features/alarm/list/alarm_list_vm.dart';
import 'features/alarm/set/set_alarm_vu.dart';
import 'features/alarm/set/set_alarm_vm.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database for web
  if (kIsWeb) {
    // Initialize for web
    databaseFactory = databaseFactoryFfiWeb;
  }
  
  // Initialize database service
  final databaseService = DatabaseService();
  await databaseService.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SetAlarmVm()),
        ChangeNotifierProvider(create: (_) => AlarmListVm()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alarm App',
      theme: AppTheme.themeData,
      initialRoute: '/',
      routes: {
        '/': (context) => HomeVu(viewModel: HomeVm(context)),
        '/alarm_list': (context) => AlarmListVu(viewModel: context.read<AlarmListVm>()),
        '/set_alarm': (context) => SetAlarmVu(viewModel: context.read<SetAlarmVm>()),
      },
    );
  }
}
