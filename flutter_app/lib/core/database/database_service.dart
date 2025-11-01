import 'dart:async';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/logger.dart';
import 'database_exceptions.dart';

/// SQLite database service for managing local data storage
class DatabaseService {
  static const String _databaseName = 'oratore.db';
  static const int _databaseVersion = 1;
  
  // Table names
  static const String practiceSessionsTable = 'practice_sessions';
  static const String userPreferencesTable = 'user_preferences';
  
  Database? _database;
  static DatabaseService? _instance;
  
  DatabaseService._internal();
  
  /// Singleton instance of DatabaseService
  static DatabaseService get instance {
    _instance ??= DatabaseService._internal();
    return _instance!;
  }
  
  /// Get database instance, initializing if necessary
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }
  
  /// Initialize the database with schema and migrations
  Future<Database> _initDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, _databaseName);
      
      Logger.info('Initializing database at: $path');
      
      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onOpen: _onOpen,
      );
    } catch (e) {
      Logger.error('Failed to initialize database: $e');
      throw DatabaseInitializationException(
        'Failed to initialize database',
        details: 'Database path: ${await getDatabasesPath()}/$_databaseName',
        originalError: e,
      );
    }
  }
  
  /// Create database schema on first run
  Future<void> _onCreate(Database db, int version) async {
    Logger.info('Creating database schema version $version');
    
    await _createPracticeSessionsTable(db);
    await _createUserPreferencesTable(db);
    
    Logger.info('Database schema created successfully');
  }
  
  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    Logger.info('Upgrading database from version $oldVersion to $newVersion');
    
    try {
      // Handle future schema migrations here
      // For now, we only have version 1
      if (oldVersion < newVersion) {
        Logger.info('No migration needed for version $oldVersion to $newVersion');
      }
    } catch (e) {
      Logger.error('Database migration failed: $e');
      throw DatabaseMigrationException(
        'Failed to migrate database',
        oldVersion,
        newVersion,
        originalError: e,
      );
    }
  }
  
  /// Called when database is opened
  Future<void> _onOpen(Database db) async {
    Logger.info('Database opened successfully');
    
    // Enable foreign key constraints
    await db.execute('PRAGMA foreign_keys = ON');
  }
  
  /// Create practice sessions table
  Future<void> _createPracticeSessionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $practiceSessionsTable (
        id TEXT PRIMARY KEY,
        mode TEXT NOT NULL,
        duration TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        topic TEXT,
        transcript TEXT,
        feedback_json TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    
    // Create indexes for better query performance
    await db.execute('''
      CREATE INDEX idx_practice_sessions_created_at 
      ON $practiceSessionsTable (created_at DESC)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_practice_sessions_mode 
      ON $practiceSessionsTable (mode)
    ''');
  }
  
  /// Create user preferences table
  Future<void> _createUserPreferencesTable(Database db) async {
    await db.execute('''
      CREATE TABLE $userPreferencesTable (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
  
  /// Execute a transaction with proper error handling
  Future<T> executeTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    
    try {
      return await db.transaction<T>((txn) async {
        return await action(txn);
      });
    } catch (e) {
      Logger.error('Transaction failed: $e');
      throw DatabaseTransactionException(
        'Database transaction failed',
        originalError: e,
      );
    }
  }
  
  /// Execute a raw query with error handling
  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    final db = await database;
    
    try {
      Logger.debug('Executing query: $sql');
      return await db.rawQuery(sql, arguments);
    } catch (e) {
      Logger.error('Query failed: $sql, Error: $e');
      throw DatabaseQueryException(
        'Database query failed',
        sql,
        arguments: arguments,
        originalError: e,
      );
    }
  }
  
  /// Execute a raw insert/update/delete with error handling
  Future<int> rawExecute(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    final db = await database;
    
    try {
      Logger.debug('Executing statement: $sql');
      return await db.rawInsert(sql, arguments);
    } catch (e) {
      Logger.error('Statement failed: $sql, Error: $e');
      throw DatabaseQueryException(
        'Database statement failed',
        sql,
        arguments: arguments,
        originalError: e,
      );
    }
  }
  
  /// Get database information for debugging
  Future<Map<String, dynamic>> getDatabaseInfo() async {
    final db = await database;
    
    final version = await db.getVersion();
    final path = db.path;
    
    // Get table information
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );
    
    return {
      'version': version,
      'path': path,
      'tables': tables.map((t) => t['name']).toList(),
    };
  }
  
  /// Close database connection
  Future<void> close() async {
    if (_database != null) {
      Logger.info('Closing database connection');
      await _database!.close();
      _database = null;
    }
  }
  
  /// Delete database file (for testing or reset)
  Future<void> deleteDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, _databaseName);
      
      await close();
      await databaseFactory.deleteDatabase(path);
      
      Logger.info('Database deleted successfully');
    } catch (e) {
      Logger.error('Failed to delete database: $e');
      rethrow;
    }
  }
}