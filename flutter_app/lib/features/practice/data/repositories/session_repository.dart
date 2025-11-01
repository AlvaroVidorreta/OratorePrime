import '../../../../shared/models/practice_session.dart';
import '../../../../shared/models/enums.dart';

/// Abstract repository interface for practice session data operations
abstract class SessionRepository {
  /// Save a practice session to storage
  Future<void> saveSession(PracticeSession session);
  
  /// Retrieve a practice session by ID
  Future<PracticeSession?> getSession(String id);
  
  /// Retrieve all practice sessions
  Future<List<PracticeSession>> getAllSessions();
  
  /// Update an existing practice session
  Future<void> updateSession(PracticeSession session);
  
  /// Delete a practice session by ID
  Future<void> deleteSession(String id);
  
  /// Delete all practice sessions
  Future<void> deleteAllSessions();
  
  /// Get sessions filtered by practice mode
  Future<List<PracticeSession>> getSessionsByMode(PracticeMode mode);
  
  /// Get sessions filtered by difficulty level
  Future<List<PracticeSession>> getSessionsByDifficulty(DifficultyLevel difficulty);
  
  /// Get sessions within a date range
  Future<List<PracticeSession>> getSessionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
  
  /// Get sessions sorted by creation date (newest first by default)
  Future<List<PracticeSession>> getSessionsSorted({
    bool ascending = false,
    int? limit,
    int? offset,
  });
  
  /// Get sessions with completed analysis (has feedback)
  Future<List<PracticeSession>> getCompletedSessions();
  
  /// Get sessions without completed analysis (no feedback)
  Future<List<PracticeSession>> getIncompleteSession();
  
  /// Search sessions by topic or transcript content
  Future<List<PracticeSession>> searchSessions(String query);
  
  /// Get session count by mode
  Future<Map<PracticeMode, int>> getSessionCountByMode();
  
  /// Get average scores by difficulty level
  Future<Map<DifficultyLevel, double>> getAverageScoresByDifficulty();
  
  /// Get sessions for progress tracking (with scores over time)
  Future<List<PracticeSession>> getSessionsForProgress({
    DateTime? since,
    int? limit,
  });
  
  /// Batch insert multiple sessions (for data import/sync)
  Future<void> batchInsertSessions(List<PracticeSession> sessions);
  
  /// Batch delete multiple sessions by IDs
  Future<void> batchDeleteSessions(List<String> sessionIds);
  
  /// Get total count of all sessions
  Future<int> getTotalSessionCount();
  
  /// Check if a session exists by ID
  Future<bool> sessionExists(String id);
}