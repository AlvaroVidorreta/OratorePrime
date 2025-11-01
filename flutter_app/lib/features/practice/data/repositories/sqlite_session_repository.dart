import 'dart:convert';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/database/database_exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/models/practice_session.dart';
import '../../../../shared/models/analysis_result.dart';
import '../../../../shared/models/enums.dart';
import 'session_repository.dart';

/// SQLite implementation of SessionRepository
class SqliteSessionRepository implements SessionRepository {
  final DatabaseService _databaseService;
  
  static const String _tableName = DatabaseService.practiceSessionsTable;
  
  SqliteSessionRepository(this._databaseService);
  
  @override
  Future<void> saveSession(PracticeSession session) async {
    try {
      Logger.debug('Saving session: ${session.id}');
      
      final db = await _databaseService.database;
      
      final sessionData = _sessionToMap(session);
      
      await db.insert(
        _tableName,
        sessionData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      Logger.info('Session saved successfully: ${session.id}');
    } catch (e) {
      Logger.error('Failed to save session ${session.id}: $e');
      throw DatabaseQueryException(
        'Failed to save practice session',
        'INSERT INTO $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<PracticeSession?> getSession(String id) async {
    try {
      Logger.debug('Retrieving session: $id');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      if (results.isEmpty) {
        Logger.debug('Session not found: $id');
        return null;
      }
      
      final session = _mapToSession(results.first);
      Logger.debug('Session retrieved successfully: $id');
      return session;
    } catch (e) {
      Logger.error('Failed to retrieve session $id: $e');
      throw DatabaseQueryException(
        'Failed to retrieve practice session',
        'SELECT FROM $_tableName WHERE id = ?',
        arguments: [id],
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getAllSessions() async {
    try {
      Logger.debug('Retrieving all sessions');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.info('Retrieved ${sessions.length} sessions');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve all sessions: $e');
      throw DatabaseQueryException(
        'Failed to retrieve all practice sessions',
        'SELECT FROM $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> updateSession(PracticeSession session) async {
    try {
      Logger.debug('Updating session: ${session.id}');
      
      final db = await _databaseService.database;
      
      final sessionData = _sessionToMap(session);
      
      final rowsAffected = await db.update(
        _tableName,
        sessionData,
        where: 'id = ?',
        whereArgs: [session.id],
      );
      
      if (rowsAffected == 0) {
        throw RecordNotFoundException(_tableName, session.id);
      }
      
      Logger.info('Session updated successfully: ${session.id}');
    } catch (e) {
      Logger.error('Failed to update session ${session.id}: $e');
      if (e is RecordNotFoundException) rethrow;
      throw DatabaseQueryException(
        'Failed to update practice session',
        'UPDATE $_tableName SET ... WHERE id = ?',
        arguments: [session.id],
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> deleteSession(String id) async {
    try {
      Logger.debug('Deleting session: $id');
      
      final db = await _databaseService.database;
      
      final rowsAffected = await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (rowsAffected == 0) {
        throw RecordNotFoundException(_tableName, id);
      }
      
      Logger.info('Session deleted successfully: $id');
    } catch (e) {
      Logger.error('Failed to delete session $id: $e');
      if (e is RecordNotFoundException) rethrow;
      throw DatabaseQueryException(
        'Failed to delete practice session',
        'DELETE FROM $_tableName WHERE id = ?',
        arguments: [id],
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> deleteAllSessions() async {
    try {
      Logger.debug('Deleting all sessions');
      
      final db = await _databaseService.database;
      
      final rowsAffected = await db.delete(_tableName);
      
      Logger.info('Deleted $rowsAffected sessions');
    } catch (e) {
      Logger.error('Failed to delete all sessions: $e');
      throw DatabaseQueryException(
        'Failed to delete all practice sessions',
        'DELETE FROM $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getSessionsByMode(PracticeMode mode) async {
    try {
      Logger.debug('Retrieving sessions by mode: ${mode.value}');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'mode = ?',
        whereArgs: [mode.value],
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} sessions for mode: ${mode.value}');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve sessions by mode ${mode.value}: $e');
      throw DatabaseQueryException(
        'Failed to retrieve sessions by mode',
        'SELECT FROM $_tableName WHERE mode = ?',
        arguments: [mode.value],
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getSessionsByDifficulty(DifficultyLevel difficulty) async {
    try {
      Logger.debug('Retrieving sessions by difficulty: ${difficulty.value}');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'difficulty = ?',
        whereArgs: [difficulty.value],
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} sessions for difficulty: ${difficulty.value}');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve sessions by difficulty ${difficulty.value}: $e');
      throw DatabaseQueryException(
        'Failed to retrieve sessions by difficulty',
        'SELECT FROM $_tableName WHERE difficulty = ?',
        arguments: [difficulty.value],
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getSessionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      Logger.debug('Retrieving sessions by date range: $startDate to $endDate');
      
      final db = await _databaseService.database;
      
      final startTimestamp = startDate.millisecondsSinceEpoch;
      final endTimestamp = endDate.millisecondsSinceEpoch;
      
      final results = await db.query(
        _tableName,
        where: 'created_at BETWEEN ? AND ?',
        whereArgs: [startTimestamp, endTimestamp],
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} sessions in date range');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve sessions by date range: $e');
      throw DatabaseQueryException(
        'Failed to retrieve sessions by date range',
        'SELECT FROM $_tableName WHERE created_at BETWEEN ? AND ?',
        arguments: [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
        originalError: e,
      );
    }
  }  

  @override
  Future<List<PracticeSession>> getSessionsSorted({
    bool ascending = false,
    int? limit,
    int? offset,
  }) async {
    try {
      Logger.debug('Retrieving sorted sessions (ascending: $ascending, limit: $limit, offset: $offset)');
      
      final db = await _databaseService.database;
      
      final orderBy = ascending ? 'created_at ASC' : 'created_at DESC';
      
      final results = await db.query(
        _tableName,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} sorted sessions');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve sorted sessions: $e');
      throw DatabaseQueryException(
        'Failed to retrieve sorted sessions',
        'SELECT FROM $_tableName ORDER BY created_at',
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getCompletedSessions() async {
    try {
      Logger.debug('Retrieving completed sessions');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'transcript IS NOT NULL AND feedback_json IS NOT NULL',
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} completed sessions');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve completed sessions: $e');
      throw DatabaseQueryException(
        'Failed to retrieve completed sessions',
        'SELECT FROM $_tableName WHERE transcript IS NOT NULL AND feedback_json IS NOT NULL',
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getIncompleteSession() async {
    try {
      Logger.debug('Retrieving incomplete sessions');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'transcript IS NULL OR feedback_json IS NULL',
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} incomplete sessions');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve incomplete sessions: $e');
      throw DatabaseQueryException(
        'Failed to retrieve incomplete sessions',
        'SELECT FROM $_tableName WHERE transcript IS NULL OR feedback_json IS NULL',
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> searchSessions(String query) async {
    try {
      Logger.debug('Searching sessions with query: $query');
      
      final db = await _databaseService.database;
      
      final searchPattern = '%$query%';
      
      final results = await db.query(
        _tableName,
        where: 'topic LIKE ? OR transcript LIKE ?',
        whereArgs: [searchPattern, searchPattern],
        orderBy: 'created_at DESC',
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Found ${sessions.length} sessions matching query: $query');
      return sessions;
    } catch (e) {
      Logger.error('Failed to search sessions with query $query: $e');
      throw DatabaseQueryException(
        'Failed to search sessions',
        'SELECT FROM $_tableName WHERE topic LIKE ? OR transcript LIKE ?',
        arguments: ['%$query%', '%$query%'],
        originalError: e,
      );
    }
  }
  
  @override
  Future<Map<PracticeMode, int>> getSessionCountByMode() async {
    try {
      Logger.debug('Retrieving session count by mode');
      
      final db = await _databaseService.database;
      
      final results = await db.rawQuery('''
        SELECT mode, COUNT(*) as count 
        FROM $_tableName 
        GROUP BY mode
      ''');
      
      final countMap = <PracticeMode, int>{};
      
      for (final result in results) {
        final modeString = result['mode'] as String;
        final count = result['count'] as int;
        
        try {
          final mode = PracticeMode.fromString(modeString);
          countMap[mode] = count;
        } catch (e) {
          Logger.warning('Unknown practice mode in database: $modeString');
        }
      }
      
      Logger.debug('Retrieved session counts for ${countMap.length} modes');
      return countMap;
    } catch (e) {
      Logger.error('Failed to retrieve session count by mode: $e');
      throw DatabaseQueryException(
        'Failed to retrieve session count by mode',
        'SELECT mode, COUNT(*) FROM $_tableName GROUP BY mode',
        originalError: e,
      );
    }
  }
  
  @override
  Future<Map<DifficultyLevel, double>> getAverageScoresByDifficulty() async {
    try {
      Logger.debug('Retrieving average scores by difficulty');
      
      final db = await _databaseService.database;
      
      final results = await db.rawQuery('''
        SELECT difficulty, 
               AVG(CAST(JSON_EXTRACT(feedback_json, '\$.overallScore') AS REAL)) as avg_score
        FROM $_tableName 
        WHERE feedback_json IS NOT NULL
        GROUP BY difficulty
      ''');
      
      final averageMap = <DifficultyLevel, double>{};
      
      for (final result in results) {
        final difficultyString = result['difficulty'] as String;
        final avgScore = result['avg_score'] as double?;
        
        if (avgScore != null) {
          try {
            final difficulty = DifficultyLevel.fromString(difficultyString);
            averageMap[difficulty] = avgScore;
          } catch (e) {
            Logger.warning('Unknown difficulty level in database: $difficultyString');
          }
        }
      }
      
      Logger.debug('Retrieved average scores for ${averageMap.length} difficulty levels');
      return averageMap;
    } catch (e) {
      Logger.error('Failed to retrieve average scores by difficulty: $e');
      throw DatabaseQueryException(
        'Failed to retrieve average scores by difficulty',
        'SELECT difficulty, AVG(...) FROM $_tableName GROUP BY difficulty',
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<PracticeSession>> getSessionsForProgress({
    DateTime? since,
    int? limit,
  }) async {
    try {
      Logger.debug('Retrieving sessions for progress tracking');
      
      final db = await _databaseService.database;
      
      String whereClause = 'feedback_json IS NOT NULL';
      List<Object?> whereArgs = [];
      
      if (since != null) {
        whereClause += ' AND created_at >= ?';
        whereArgs.add(since.millisecondsSinceEpoch);
      }
      
      final results = await db.query(
        _tableName,
        where: whereClause,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
        orderBy: 'created_at ASC',
        limit: limit,
      );
      
      final sessions = results.map(_mapToSession).toList();
      Logger.debug('Retrieved ${sessions.length} sessions for progress tracking');
      return sessions;
    } catch (e) {
      Logger.error('Failed to retrieve sessions for progress: $e');
      throw DatabaseQueryException(
        'Failed to retrieve sessions for progress',
        'SELECT FROM $_tableName WHERE feedback_json IS NOT NULL',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> batchInsertSessions(List<PracticeSession> sessions) async {
    if (sessions.isEmpty) return;
    
    try {
      Logger.debug('Batch inserting ${sessions.length} sessions');
      
      await _databaseService.executeTransaction((txn) async {
        for (final session in sessions) {
          final sessionData = _sessionToMap(session);
          await txn.insert(
            _tableName,
            sessionData,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      
      Logger.info('Batch inserted ${sessions.length} sessions successfully');
    } catch (e) {
      Logger.error('Failed to batch insert sessions: $e');
      throw DatabaseTransactionException(
        'Failed to batch insert practice sessions',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> batchDeleteSessions(List<String> sessionIds) async {
    if (sessionIds.isEmpty) return;
    
    try {
      Logger.debug('Batch deleting ${sessionIds.length} sessions');
      
      await _databaseService.executeTransaction((txn) async {
        for (final id in sessionIds) {
          await txn.delete(
            _tableName,
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      });
      
      Logger.info('Batch deleted ${sessionIds.length} sessions successfully');
    } catch (e) {
      Logger.error('Failed to batch delete sessions: $e');
      throw DatabaseTransactionException(
        'Failed to batch delete practice sessions',
        originalError: e,
      );
    }
  }
  
  @override
  Future<int> getTotalSessionCount() async {
    try {
      Logger.debug('Retrieving total session count');
      
      final db = await _databaseService.database;
      
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM $_tableName');
      final count = result.first['count'] as int;
      
      Logger.debug('Total session count: $count');
      return count;
    } catch (e) {
      Logger.error('Failed to retrieve total session count: $e');
      throw DatabaseQueryException(
        'Failed to retrieve total session count',
        'SELECT COUNT(*) FROM $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<bool> sessionExists(String id) async {
    try {
      Logger.debug('Checking if session exists: $id');
      
      final db = await _databaseService.database;
      
      final result = await db.query(
        _tableName,
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      final exists = result.isNotEmpty;
      Logger.debug('Session $id exists: $exists');
      return exists;
    } catch (e) {
      Logger.error('Failed to check if session exists $id: $e');
      throw DatabaseQueryException(
        'Failed to check session existence',
        'SELECT id FROM $_tableName WHERE id = ?',
        arguments: [id],
        originalError: e,
      );
    }
  }
  
  /// Convert PracticeSession to database map
  Map<String, dynamic> _sessionToMap(PracticeSession session) {
    return {
      'id': session.id,
      'mode': session.mode.value,
      'duration': session.duration.value,
      'difficulty': session.difficulty.value,
      'topic': session.topic,
      'transcript': session.transcript,
      'feedback_json': session.feedback != null 
          ? jsonEncode(session.feedback!.toJson()) 
          : null,
      'created_at': session.createdAt.millisecondsSinceEpoch,
    };
  }
  
  /// Convert database map to PracticeSession
  PracticeSession _mapToSession(Map<String, dynamic> map) {
    AnalysisResult? feedback;
    if (map['feedback_json'] != null) {
      try {
        final feedbackJson = jsonDecode(map['feedback_json'] as String);
        feedback = AnalysisResult.fromJson(feedbackJson);
      } catch (e) {
        Logger.warning('Failed to parse feedback JSON for session ${map['id']}: $e');
      }
    }
    
    return PracticeSession(
      id: map['id'] as String,
      mode: PracticeMode.fromString(map['mode'] as String),
      duration: SessionDuration.fromString(map['duration'] as String),
      difficulty: DifficultyLevel.fromString(map['difficulty'] as String),
      topic: map['topic'] as String?,
      transcript: map['transcript'] as String?,
      feedback: feedback,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}