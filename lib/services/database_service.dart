import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Service class to handle all database operations for alarms
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;
  final _alarmsController = StreamController<List<Map<String, dynamic>>>.broadcast();

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    await initialize();
    return _database!;
  }

  Future<void> initialize() async {
    debugPrint('==========================================');
    debugPrint('INITIALIZING DATABASE SERVICE');
    debugPrint('==========================================');

    await _initDatabase();
    
    // Load initial alarms
    final alarms = await getAlarms();
    _alarmsController.add(alarms);
    debugPrint('Database service initialized with ${alarms.length} alarms');
    debugPrint('==========================================');
  }

  Future<void> _initDatabase() async {
    debugPrint('Initializing SQLite Database...');
    String path = join(await getDatabasesPath(), 'alarm_app.db');
    debugPrint('Database path: $path');
    
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE alarms(
            id TEXT PRIMARY KEY,
            time TEXT NOT NULL,
            isActive INTEGER NOT NULL,
            days TEXT NOT NULL,
            label TEXT,
            createdAt INTEGER NOT NULL,
            notificationId INTEGER
          )
        ''');
      },
    );
    debugPrint('SQLite Database initialized successfully');
  }

  Stream<List<Map<String, dynamic>>> alarmsStream() {
    return _alarmsController.stream;
  }

  Future<void> insertAlarm(Map<String, dynamic> alarm) async {
    debugPrint('DatabaseService: Inserting alarm...');
    final data = {
      ...alarm,
      'isActive': alarm['isActive'] ? 1 : 0,
      'days': (alarm['days'] as List).join(','),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
    
    debugPrint('DatabaseService: Formatted data for insert: $data');

    await _database!.insert(
      'alarms',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    debugPrint('DatabaseService: Insert successful, fetching updated alarms...');
    final alarms = await getAlarms();
    debugPrint('DatabaseService: Current alarms after insert: $alarms');
    _alarmsController.add(alarms);
  }

  Future<List<Map<String, dynamic>>> getAlarms() async {
    debugPrint('DatabaseService: Getting all alarms...');
    final results = await _database!.query('alarms', orderBy: 'createdAt DESC');
    debugPrint('DatabaseService: Raw database results: $results');
    
    final formattedResults = results.map((map) => {
      ...map,
      'isActive': map['isActive'] == 1,
      'days': map['days'].toString().split(',').where((day) => day.isNotEmpty).toList(),
    }).toList();
    
    debugPrint('DatabaseService: Formatted results: $formattedResults');
    return formattedResults;
  }

  Future<void> updateAlarm(String id, Map<String, dynamic> updates) async {
    debugPrint('DatabaseService: Updating alarm $id with data: $updates');
    
    final data = {
      ...updates,
    };

    // Handle isActive conversion
    if (updates.containsKey('isActive')) {
      data['isActive'] = updates['isActive'] ? 1 : 0;
    }

    // Handle days conversion
    if (updates.containsKey('days')) {
      if (updates['days'] is List) {
        data['days'] = (updates['days'] as List).map((day) => day.toString()).join(',');
      } else if (updates['days'] is String) {
        data['days'] = updates['days'];
      }
    }
    
    debugPrint('DatabaseService: Formatted update data: $data');

    await _database!.update(
      'alarms',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
    
    final updatedAlarms = await getAlarms();
    debugPrint('DatabaseService: Alarms after update: $updatedAlarms');
    _alarmsController.add(updatedAlarms);
  }

  Future<void> deleteAlarm(String id) async {
    await _database!.delete(
      'alarms',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    final alarms = await getAlarms();
    _alarmsController.add(alarms);
  }

  Future<void> toggleAlarmActive(String id, bool value) async {
    debugPrint('DatabaseService: Toggling alarm $id to ${value ? 'active' : 'inactive'}');
    try {
      await updateAlarm(id, {'isActive': value});
      debugPrint('DatabaseService: Toggle successful');
    } catch (e) {
      debugPrint('DatabaseService: Error toggling alarm: $e');
      rethrow;
    }
  }

  void dispose() {
    _alarmsController.close();
  }
} 