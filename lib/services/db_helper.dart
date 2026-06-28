import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/user.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  /// Called when the DB is brand new (fresh install).
  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        passwordHash TEXT NOT NULL
      )
    ''');

    // Expenses table — includes userId for per-user scoping
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');
  }

  /// Called when upgrading from v1 → v2 (existing installs).
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Create users table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          passwordHash TEXT NOT NULL
        )
      ''');

      // Add userId column to existing expenses table (nullable for old rows)
      await db.execute(
          'ALTER TABLE expenses ADD COLUMN userId INTEGER NOT NULL DEFAULT 0');
    }
  }

  // ─── User Operations ───────────────────────────────────────────────────────

  /// Insert a new user; returns the inserted [User] with its generated id.
  Future<User> insertUser(User user) async {
    final db = await instance.database;
    final id = await db.insert('users', {
      'name': user.name,
      'email': user.email,
      'passwordHash': user.passwordHash,
    });
    return User(
      id: id,
      name: user.name,
      email: user.email,
      passwordHash: user.passwordHash,
    );
  }

  /// Look up a user by email for login. Returns `null` if not found.
  Future<User?> getUserByEmail(String email) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  // ─── Expense Operations ────────────────────────────────────────────────────

  /// Insert an expense belonging to [userId].
  Future<Expense> insertExpense(Expense expense, {required int userId}) async {
    final db = await instance.database;
    final id = await db.insert('expenses', {
      'userId': userId,
      'title': expense.title,
      'amount': expense.amount,
      'category': expense.category,
      'date': expense.date.toIso8601String(),
    });
    return Expense(
      id: id,
      title: expense.title,
      amount: expense.amount,
      category: expense.category,
      date: expense.date,
    );
  }

  /// Get all expenses for a specific user, ordered newest first.
  Future<List<Expense>> getExpenses({required int userId}) async {
    final db = await instance.database;
    final maps = await db.query(
      'expenses',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return maps.map((m) => Expense.fromMap(m)).toList();
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await instance.database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
