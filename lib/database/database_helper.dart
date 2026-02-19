import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite helper for local auth (users table).
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _db;

  DatabaseHelper._();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static const String _usersTable = 'users';

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'jewelry_store.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_usersTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT NOT NULL UNIQUE,
            username TEXT,
            password_hash TEXT NOT NULL,
            name TEXT,
            role TEXT NOT NULL DEFAULT 'user',
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertUser({
    required String email,
    String? username,
    required String passwordHash,
    String? name,
    String role = 'user',
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return db.insert(
      _usersTable,
      {
        'email': email.trim().toLowerCase(),
        'username': username?.trim(),
        'password_hash': passwordHash,
        'name': name?.trim(),
        'role': role,
        'created_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> findUserByEmailOrUsername(String emailOrUsername) async {
    final db = await database;
    final key = emailOrUsername.trim().toLowerCase();
    final rows = await db.query(
      _usersTable,
      where: 'LOWER(email) = ? OR LOWER(username) = ?',
      whereArgs: [key, key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<Map<String, dynamic>?> findUserById(int id) async {
    final db = await database;
    final rows = await db.query(_usersTable, where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}
