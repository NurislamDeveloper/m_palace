import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';
import '../constants/database_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), DatabaseConstants.databaseName);
    print('DatabaseHelper: Database path: $path');
    
    // Check if database file exists
    final file = File(path);
    final exists = await file.exists();
    print('DatabaseHelper: Database file exists: $exists');
    
    return await openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _onCreate,
      onOpen: (db) {
        print('DatabaseHelper: Database opened successfully');
        // Check if tables exist
        db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'").then((tables) {
          print('DatabaseHelper: Existing tables: ${tables.map((t) => t['name']).toList()}');
        });
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('DatabaseHelper: Creating database tables...');
    // Create users table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.userTable} (
        ${DatabaseConstants.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.name} TEXT NOT NULL,
        ${DatabaseConstants.email} TEXT UNIQUE NOT NULL,
        ${DatabaseConstants.passwordHash} TEXT NOT NULL,
        ${DatabaseConstants.salt} TEXT NOT NULL,
        ${DatabaseConstants.createdAt} INTEGER NOT NULL,
        ${DatabaseConstants.updatedAt} INTEGER NOT NULL
      )
    ''');

    // Create word_cards table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.wordCardTable} (
        ${DatabaseConstants.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.userId} INTEGER NOT NULL,
        ${DatabaseConstants.word} TEXT NOT NULL,
        ${DatabaseConstants.definition} TEXT NOT NULL,
        ${DatabaseConstants.imagePath} TEXT,
        ${DatabaseConstants.palaceLocation} TEXT,
        ${DatabaseConstants.exampleSentences} TEXT,
        ${DatabaseConstants.createdAt} INTEGER NOT NULL,
        ${DatabaseConstants.lastReviewed} INTEGER,
        ${DatabaseConstants.learningDate} INTEGER,
        ${DatabaseConstants.isLearned} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.reviewCount} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${DatabaseConstants.userId}) REFERENCES ${DatabaseConstants.userTable} (${DatabaseConstants.id}) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_word_cards_user_id ON ${DatabaseConstants.wordCardTable} (${DatabaseConstants.userId})
    ''');

    await db.execute('''
      CREATE INDEX idx_word_cards_is_learned ON ${DatabaseConstants.wordCardTable} (${DatabaseConstants.isLearned})
    ''');

    await db.execute('''
      CREATE INDEX idx_word_cards_last_reviewed ON ${DatabaseConstants.wordCardTable} (${DatabaseConstants.lastReviewed})
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  // Debug method to check users in database
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    final users = await db.query(DatabaseConstants.userTable);
    print('DatabaseHelper: Found ${users.length} users in database');
    for (var user in users) {
      print('DatabaseHelper: User - ID: ${user[DatabaseConstants.id]}, Email: ${user[DatabaseConstants.email]}, Name: ${user[DatabaseConstants.name]}');
    }
    return users;
  }

  // Method to verify database persistence
  Future<void> verifyDatabasePersistence() async {
    final db = await database;
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
    print('DatabaseHelper: All tables: ${tables.map((t) => t['name']).toList()}');
    
    final userCount = await db.rawQuery("SELECT COUNT(*) as count FROM ${DatabaseConstants.userTable}");
    print('DatabaseHelper: User count: ${userCount.first['count']}');
  }
}
