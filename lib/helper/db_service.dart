import 'package:calender/Model/task_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBService {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'tasks.db');
    return openDatabase(path, version: 1, onCreate: (db, version) {
      return db.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          description TEXT,
          date TEXT,
          time TEXT
        )
      ''');
    });
  }

  static Future<int> insertTask(Task task) async {
    final dbClient = await db;
    return dbClient.insert('tasks', task.toMap());
  }

  static Future<List<Task>> getAllTasks() async {
    final dbClient = await db;
    final maps = await dbClient.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  static Future<List<Task>> getTasksForDate(DateTime date) async {
    final dbClient = await db;
    final dateOnly = DateTime(date.year, date.month, date.day).toIso8601String().split('T')[0];

    final result = await dbClient.query(
      'tasks',
      where: 'date LIKE ?',
      whereArgs: ['$dateOnly%'],
    );

    return result.map((e) => Task.fromMap(e)).toList();
  }

  static Future<int> updateTask(Task task) async {
    final dbClient = await db;
    return dbClient.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  static Future<int> deleteTask(int id) async {
    final dbClient = await db;
    return dbClient.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}

