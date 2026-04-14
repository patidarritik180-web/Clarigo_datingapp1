import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

// Interview: This is a Singleton class — only ONE instance exists in the whole app
// We use a private constructor + static instance for this
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  // Getter — creates database if it doesn't exist, returns it if it does
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // getDatabasesPath() finds the correct folder on the phone to store db
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'clarigo.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables, // called only first time app runs
    );
  }

  // Creates all tables when app runs for first time
  Future<void> _createTables(Database db, int version) async {
    // Table 1: registered users (for login/register)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Table 2: accepted users (swiped right)
    await db.execute('''
      CREATE TABLE accepted_users (
        id INTEGER PRIMARY KEY,
        firstName TEXT,
        lastName TEXT,
        email TEXT,
        phone TEXT,
        image TEXT,
        age INTEGER,
        city TEXT
      )
    ''');

    // Table 3: rejected users (swiped left)
    await db.execute('''
      CREATE TABLE rejected_users (
        id INTEGER PRIMARY KEY,
        firstName TEXT,
        lastName TEXT,
        email TEXT,
        phone TEXT,
        image TEXT,
        age INTEGER,
        city TEXT
      )
    ''');
  }

  // ── USER AUTH METHODS ──────────────────────────────────────────────────────

  // Register: insert new user into users table
  Future<bool> registerUser(String name, String email, String password) async {
    final db = await database;
    try {
      await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
      });
      return true; // success
    } catch (e) {
      return false; // email already exists (UNIQUE constraint)
    }
  }

  // Login: check if email + password match a record
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) return result.first;
    return null; // no match found
  }

  // ── SWIPE METHODS ──────────────────────────────────────────────────────────

  // Save accepted user to database
  Future<void> saveAcceptedUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'accepted_users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Save rejected user to database
  Future<void> saveRejectedUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'rejected_users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all accepted users
  Future<List<UserModel>> getAcceptedUsers() async {
    final db = await database;
    final result = await db.query('accepted_users');
    return result.map((map) => UserModel(
      id: map['id'] as int,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      image: map['image'] as String,
      age: map['age'] as int,
      city: map['city'] as String,
    )).toList();
  }

  // Get all rejected users
  Future<List<UserModel>> getRejectedUsers() async {
    final db = await database;
    final result = await db.query('rejected_users');
    return result.map((map) => UserModel(
      id: map['id'] as int,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      image: map['image'] as String,
      age: map['age'] as int,
      city: map['city'] as String,
    )).toList();
  }
}