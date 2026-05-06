import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final options = OpenDatabaseOptions(
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );

    if (kIsWeb) {
      final factory = databaseFactoryFfiWeb;
      return await factory.openDatabase(
        'student_schedule.db',
        options: options,
      );
    }

    if (_isDesktop) {
      sqfliteFfiInit();
      final factory = databaseFactoryFfi;
      final dbPath = await factory.getDatabasesPath();
      final path = join(dbPath, 'student_schedule.db');
      return await factory.openDatabase(path, options: options);
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'student_schedule.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE fixed_schedules ADD COLUMN meta_data TEXT');
    }

    if (oldVersion < 3) {
      await _createEventsTable(db);
    }

    if (oldVersion < 4) {
      await db.delete('events');
      await db.delete('fixed_schedules');
      await db.delete('categories');
      await db.delete('semesters');
      await _seedDefaultSemester(db);
    }

    if (oldVersion < 5) {
      // Add description, reminders, recurrence to fixed_schedules
      try {
        await db.execute(
          'ALTER TABLE fixed_schedules ADD COLUMN description TEXT',
        );
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }
      try {
        await db.execute(
          'ALTER TABLE fixed_schedules ADD COLUMN remind_minutes_before INTEGER DEFAULT 0',
        );
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }
      try {
        await db.execute(
          'ALTER TABLE fixed_schedules ADD COLUMN recurrence_rule TEXT',
        );
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }

      // Add description, reminders, recurrence to events
      try {
        await db.execute('ALTER TABLE events ADD COLUMN description TEXT');
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }
      try {
        await db.execute(
          'ALTER TABLE events ADD COLUMN remind_minutes_before INTEGER DEFAULT 0',
        );
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }
      try {
        await db.execute('ALTER TABLE events ADD COLUMN recurrence_rule TEXT');
      } catch (error, stackTrace) {
        _ignoreMigrationError(error, stackTrace);
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. semesters table
    await db.execute('''
      CREATE TABLE semesters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 2. categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        semester_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        color TEXT NOT NULL,
        meta_data TEXT,
        FOREIGN KEY (semester_id) REFERENCES semesters (id) ON DELETE CASCADE
      )
    ''');

    // 3. fixed_schedules table
    await db.execute('''
      CREATE TABLE fixed_schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        day_of_week INTEGER NOT NULL,
        start_time_minutes INTEGER NOT NULL,
        end_time_minutes INTEGER NOT NULL,
        location TEXT,
        description TEXT,
        remind_minutes_before INTEGER DEFAULT 0,
        recurrence_rule TEXT,
        meta_data TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    await _createEventsTable(db);

    await _seedDefaultSemester(db);
  }

  Future<void> _createEventsTable(Database db) async {
    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        start_epoch INTEGER NOT NULL,
        end_epoch INTEGER NOT NULL,
        event_type TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        is_override INTEGER NOT NULL DEFAULT 0,
        location TEXT,
        description TEXT,
        remind_minutes_before INTEGER DEFAULT 0,
        recurrence_rule TEXT,
        meta_data TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_events_date ON events (start_epoch, end_epoch)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_events_category ON events (category_id)',
    );
  }

  Future<void> _seedDefaultSemester(Database db) async {
    final now = DateTime.now();
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    final start = DateTime(now.year, now.month, now.day).toIso8601String();
    final end = endOfMonth.toIso8601String();

    await db.execute('''
      INSERT INTO semesters (name, start_date, end_date, is_active)
      VALUES ('Kỳ Hiện tại', '$start', '$end', 1)
    ''');

    await db.execute('''
      INSERT INTO categories (semester_id, name, type, color)
      VALUES 
      (1, 'Học tập', 'study', '0xFF3D5AFE'),
      (1, 'Làm việc', 'work', '0xFFFF9800'),
      (1, 'Khác', 'other', '0xFFAB47BC')
    ''');
  }

  void _ignoreMigrationError(
    Object ignoredError,
    StackTrace ignoredStackTrace,
  ) {}
}
