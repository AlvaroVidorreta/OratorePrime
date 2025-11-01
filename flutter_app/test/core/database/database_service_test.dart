import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../lib/core/database/database_service.dart';
import '../../../lib/core/database/database_exceptions.dart';

void main() {
  group('DatabaseService Integration Tests', () {
    late DatabaseService databaseService;

    setUpAll(() {
      // Initialize FFI for testing
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      databaseService = DatabaseService.instance;
      // Clean up any existing database
      try {
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore if database doesn't exist
      }
    });

    tearDown(() async {
      try {
        await databaseService.close();
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore cleanup errors
      }
    });

    group('Database Initialization', () {
      test('should initialize database successfully', () async {
        // Act
        final db = await databaseService.database;

        // Assert
        expect(db, isNotNull);
        expect(db.isOpen, isTrue);
      });

      test('should create required tables', () async {
        // Act
        final db = await databaseService.database;
        
        // Check if practice_sessions table exists
        final practiceSessionsResult = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='practice_sessions'",
        );
        
        // Check if user_preferences table exists
        final userPreferencesResult = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='user_preferences'",
        );

        // Assert
        expect(practiceSessionsResult, isNotEmpty);
        expect(userPreferencesResult, isNotEmpty);
      });

      test('should create indexes for performance', () async {
        // Act
        final db = await databaseService.database;
        
        // Check if indexes exist
        final indexResult = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='index' AND name LIKE 'idx_%'",
        );

        // Assert
        expect(indexResult.length, greaterThanOrEqualTo(2));
      });

      test('should enable foreign key constraints', () async {
        // Act
        final db = await databaseService.database;
        
        // Check foreign key setting
        final result = await db.rawQuery('PRAGMA foreign_keys');

        // Assert
        expect(result.first['foreign_keys'], equals(1));
      });
    });

    group('Database Operations', () {
      test('should execute raw queries successfully', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act
        final result = await databaseService.rawQuery(
          'SELECT COUNT(*) as count FROM practice_sessions',
        );

        // Assert
        expect(result, isNotEmpty);
        expect(result.first['count'], equals(0));
      });

      test('should execute raw statements successfully', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act
        final rowsAffected = await databaseService.rawExecute(
          'INSERT INTO practice_sessions (id, mode, duration, difficulty, created_at) VALUES (?, ?, ?, ?, ?)',
          ['test-id', 'free', '5', 'moderate', DateTime.now().millisecondsSinceEpoch],
        );

        // Assert
        expect(rowsAffected, equals(1));
      });

      test('should handle transaction successfully', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act
        final result = await databaseService.executeTransaction((txn) async {
          await txn.insert('practice_sessions', {
            'id': 'test-id-1',
            'mode': 'free',
            'duration': '5',
            'difficulty': 'moderate',
            'created_at': DateTime.now().millisecondsSinceEpoch,
          });
          
          await txn.insert('practice_sessions', {
            'id': 'test-id-2',
            'mode': 'random',
            'duration': '3',
            'difficulty': 'relaxed',
            'created_at': DateTime.now().millisecondsSinceEpoch,
          });
          
          return 'success';
        });

        // Verify both records were inserted
        final count = await databaseService.rawQuery(
          'SELECT COUNT(*) as count FROM practice_sessions',
        );

        // Assert
        expect(result, equals('success'));
        expect(count.first['count'], equals(2));
      });

      test('should rollback transaction on error', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act & Assert
        expect(
          () => databaseService.executeTransaction((txn) async {
            await txn.insert('practice_sessions', {
              'id': 'test-id-1',
              'mode': 'free',
              'duration': '5',
              'difficulty': 'moderate',
              'created_at': DateTime.now().millisecondsSinceEpoch,
            });
            
            // This should cause an error (duplicate ID)
            await txn.insert('practice_sessions', {
              'id': 'test-id-1', // Same ID
              'mode': 'random',
              'duration': '3',
              'difficulty': 'relaxed',
              'created_at': DateTime.now().millisecondsSinceEpoch,
            });
          }),
          throwsA(isA<DatabaseTransactionException>()),
        );

        // Verify no records were inserted due to rollback
        final count = await databaseService.rawQuery(
          'SELECT COUNT(*) as count FROM practice_sessions',
        );
        expect(count.first['count'], equals(0));
      });
    });

    group('Error Handling', () {
      test('should throw DatabaseQueryException for invalid queries', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act & Assert
        expect(
          () => databaseService.rawQuery('SELECT * FROM non_existent_table'),
          throwsA(isA<DatabaseQueryException>()),
        );
      });

      test('should throw DatabaseQueryException for invalid statements', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act & Assert
        expect(
          () => databaseService.rawExecute('INSERT INTO non_existent_table VALUES (1)'),
          throwsA(isA<DatabaseQueryException>()),
        );
      });

      test('should provide detailed error information', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act & Assert
        try {
          await databaseService.rawQuery('SELECT * FROM non_existent_table');
          fail('Expected DatabaseQueryException');
        } catch (e) {
          expect(e, isA<DatabaseQueryException>());
          final exception = e as DatabaseQueryException;
          expect(exception.message, contains('Database query failed'));
          expect(exception.query, equals('SELECT * FROM non_existent_table'));
          expect(exception.originalError, isNotNull);
        }
      });
    });

    group('Database Information', () {
      test('should provide database information', () async {
        // Act
        final info = await databaseService.getDatabaseInfo();

        // Assert
        expect(info['version'], equals(1));
        expect(info['path'], isNotNull);
        expect(info['tables'], isA<List>());
        expect(info['tables'], contains('practice_sessions'));
        expect(info['tables'], contains('user_preferences'));
      });
    });

    group('Database Lifecycle', () {
      test('should close database connection', () async {
        // Arrange
        final db = await databaseService.database;
        expect(db.isOpen, isTrue);

        // Act
        await databaseService.close();

        // Assert
        expect(db.isOpen, isFalse);
      });

      test('should delete database file', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Act
        await databaseService.deleteDatabase();

        // Assert - Should be able to create a new database
        final newDb = await databaseService.database;
        expect(newDb, isNotNull);
        expect(newDb.isOpen, isTrue);
      });

      test('should reinitialize after deletion', () async {
        // Arrange
        await databaseService.database; // Initialize database
        
        // Insert test data
        await databaseService.rawExecute(
          'INSERT INTO practice_sessions (id, mode, duration, difficulty, created_at) VALUES (?, ?, ?, ?, ?)',
          ['test-id', 'free', '5', 'moderate', DateTime.now().millisecondsSinceEpoch],
        );
        
        // Verify data exists
        var count = await databaseService.rawQuery(
          'SELECT COUNT(*) as count FROM practice_sessions',
        );
        expect(count.first['count'], equals(1));

        // Act
        await databaseService.deleteDatabase();
        
        // Verify database is clean after reinitialization
        count = await databaseService.rawQuery(
          'SELECT COUNT(*) as count FROM practice_sessions',
        );

        // Assert
        expect(count.first['count'], equals(0));
      });
    });
  });
}