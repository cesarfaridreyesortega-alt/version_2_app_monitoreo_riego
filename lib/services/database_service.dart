import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('riego_history.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Increment version if schema changes
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE humidity_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        humidity_percent REAL NOT NULL,
        humidity_adc INTEGER NOT NULL
      )
    ''');
  }

  Future<void> insertReading(int adc, double percent) async {
    final db = await instance.database;
    final now = DateTime.now().toIso8601String();
    
    await db.insert('humidity_history', {
      'timestamp': now,
      'humidity_percent': percent,
      'humidity_adc': adc,
    });
  }

  Future<List<Map<String, dynamic>>> getReadingsSince(DateTime since) async {
    final db = await instance.database;
    final sinceStr = since.toIso8601String();

    return await db.query(
      'humidity_history',
      where: 'timestamp >= ?',
      whereArgs: [sinceStr],
      orderBy: 'timestamp ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getReadingsBetween(DateTime start, DateTime end) async {
    final db = await instance.database;

    return await db.query(
      'humidity_history',
      where: 'timestamp BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp ASC',
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
