import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/practice_session.dart';
import '../../../../shared/models/analysis_result.dart';
import '../../../../shared/models/enums.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/app_service_locator.dart';
import '../repositories/session_repository.dart';
import '../ai_analysis_repository.dart';
import '../audio_recording_repository.dart';

part 'practice_session_service.g.dart';

/// Service for managing complete practice session lifecycle
class PracticeSessionService {
  final SessionRepository _sessionRepository;
  final AiAnalysisRepository _aiAnalysisRepository;
  final AudioRecordingRepository _audioRecordingRepository;

  PracticeSessionService({
    required SessionRepository sessionRepository,
    required AiAnalysisRepository aiAnalysisRepository,
    required AudioRecordingRepository audioRecordingRepository,
  })  : _sessionRepository = sessionRepository,
        _aiAnalysisRepository = aiAnalysisRepository,
        _audioRecordingRepository = audioRecordingRepository;

  /// Create a new practice session
  Future<PracticeSession> createSession({
    required PracticeMode mode,
    required SessionDuration duration,
    required DifficultyLevel difficulty,
    String? topic,
  }) async {
    try {
      Logger.info('Creating new practice session');
      
      final session = PracticeSession(
        id: _generateSessionId(),
        mode: mode,
        duration: duration,
        difficulty: difficulty,
        topic: topic,
        createdAt: DateTime.now(),
      );

      await _sessionRepository.saveSession(session);
      
      Logger.info('Practice session created: ${session.id}');
      return session;
    } catch (e) {
      Logger.error('Failed to create practice session', error: e);
      rethrow;
    }
  }

  /// Complete a practice session with audio data
  Future<PracticeSession> completeSession({
    required String sessionId,
    required String audioData,
  }) async {
    try {
      Logger.info('Completing practice session: $sessionId');
      
      // Get the existing session
      final session = await _sessionRepository.getSession(sessionId);
      if (session == null) {
        throw RecordNotFoundException('practice_sessions', sessionId);
      }

      // Process audio and get analysis
      final transcript = await _transcribeAudio(audioData);
      final analysisResult = await _analyzeSession(
        transcript: transcript,
        mode: session.mode,
        difficulty: session.difficulty,
        topic: session.topic,
      );

      // Update session with results
      final completedSession = session.copyWith(
        transcript: transcript,
        feedback: analysisResult,
      );

      await _sessionRepository.updateSession(completedSession);
      
      Logger.info('Practice session completed: $sessionId');
      return completedSession;
    } catch (e) {
      Logger.error('Failed to complete practice session $sessionId', error: e);
      rethrow;
    }
  }

  /// Update session with transcript only (for partial completion)
  Future<PracticeSession> updateSessionWithTranscript({
    required String sessionId,
    required String transcript,
  }) async {
    try {
      Logger.info('Updating session with transcript: $sessionId');
      
      final session = await _sessionRepository.getSession(sessionId);
      if (session == null) {
        throw RecordNotFoundException('practice_sessions', sessionId);
      }

      final updatedSession = session.copyWith(transcript: transcript);
      await _sessionRepository.updateSession(updatedSession);
      
      Logger.info('Session transcript updated: $sessionId');
      return updatedSession;
    } catch (e) {
      Logger.error('Failed to update session transcript $sessionId', error: e);
      rethrow;
    }
  }

  /// Update session with analysis result
  Future<PracticeSession> updateSessionWithAnalysis({
    required String sessionId,
    required AnalysisResult analysisResult,
  }) async {
    try {
      Logger.info('Updating session with analysis: $sessionId');
      
      final session = await _sessionRepository.getSession(sessionId);
      if (session == null) {
        throw RecordNotFoundException('practice_sessions', sessionId);
      }

      final updatedSession = session.copyWith(feedback: analysisResult);
      await _sessionRepository.updateSession(updatedSession);
      
      Logger.info('Session analysis updated: $sessionId');
      return updatedSession;
    } catch (e) {
      Logger.error('Failed to update session analysis $sessionId', error: e);
      rethrow;
    }
  }

  /// Process audio data and complete session in background
  Future<void> processSessionInBackground({
    required String sessionId,
    required String audioData,
  }) async {
    try {
      Logger.info('Processing session in background: $sessionId');
      
      // This can be called without awaiting to process in background
      unawaited(_processSessionAsync(sessionId, audioData));
    } catch (e) {
      Logger.error('Failed to start background processing for session $sessionId', error: e);
    }
  }

  /// Get session by ID
  Future<PracticeSession?> getSession(String sessionId) async {
    try {
      return await _sessionRepository.getSession(sessionId);
    } catch (e) {
      Logger.error('Failed to get session $sessionId', error: e);
      rethrow;
    }
  }

  /// Get all sessions
  Future<List<PracticeSession>> getAllSessions() async {
    try {
      return await _sessionRepository.getAllSessions();
    } catch (e) {
      Logger.error('Failed to get all sessions', error: e);
      rethrow;
    }
  }

  /// Get recent sessions
  Future<List<PracticeSession>> getRecentSessions({int limit = 5}) async {
    try {
      final sessions = await _sessionRepository.getSessionsSorted(
        ascending: false,
        limit: limit,
      );
      return sessions;
    } catch (e) {
      Logger.error('Failed to get recent sessions', error: e);
      rethrow;
    }
  }

  /// Get completed sessions
  Future<List<PracticeSession>> getCompletedSessions() async {
    try {
      return await _sessionRepository.getCompletedSessions();
    } catch (e) {
      Logger.error('Failed to get completed sessions', error: e);
      rethrow;
    }
  }

  /// Get sessions for progress tracking
  Future<List<PracticeSession>> getSessionsForProgress({
    DateTime? since,
    int? limit,
  }) async {
    try {
      return await _sessionRepository.getSessionsForProgress(
        since: since,
        limit: limit,
      );
    } catch (e) {
      Logger.error('Failed to get sessions for progress', error: e);
      rethrow;
    }
  }

  /// Delete session
  Future<void> deleteSession(String sessionId) async {
    try {
      await _sessionRepository.deleteSession(sessionId);
      Logger.info('Session deleted: $sessionId');
    } catch (e) {
      Logger.error('Failed to delete session $sessionId', error: e);
      rethrow;
    }
  }

  /// Delete all sessions
  Future<void> deleteAllSessions() async {
    try {
      await _sessionRepository.deleteAllSessions();
      Logger.info('All sessions deleted');
    } catch (e) {
      Logger.error('Failed to delete all sessions', error: e);
      rethrow;
    }
  }

  /// Search sessions
  Future<List<PracticeSession>> searchSessions(String query) async {
    try {
      return await _sessionRepository.searchSessions(query);
    } catch (e) {
      Logger.error('Failed to search sessions with query: $query', error: e);
      rethrow;
    }
  }

  /// Get session statistics
  Future<SessionStatistics> getSessionStatistics() async {
    try {
      final sessions = await _sessionRepository.getAllSessions();
      final completedSessions = sessions.where((s) => s.isCompleted).toList();
      
      final totalSessions = sessions.length;
      final averageScore = completedSessions.isEmpty 
          ? 0.0 
          : completedSessions
              .map((s) => s.feedback?.overallScore ?? 0)
              .reduce((a, b) => a + b) / completedSessions.length;
      
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      final thisWeekSessions = sessions.where((s) => s.createdAt.isAfter(weekAgo)).length;
      
      return SessionStatistics(
        totalSessions: totalSessions,
        completedSessions: completedSessions.length,
        averageScore: averageScore,
        thisWeekSessions: thisWeekSessions,
      );
    } catch (e) {
      Logger.error('Failed to get session statistics', error: e);
      rethrow;
    }
  }

  /// Process session asynchronously
  Future<void> _processSessionAsync(String sessionId, String audioData) async {
    try {
      await completeSession(sessionId: sessionId, audioData: audioData);
    } catch (e) {
      Logger.error('Background processing failed for session $sessionId', error: e);
      
      // Mark session as having an error
      try {
        final session = await _sessionRepository.getSession(sessionId);
        if (session != null) {
          // Could add error state to session model if needed
          Logger.warning('Session $sessionId processing failed, session remains incomplete');
        }
      } catch (updateError) {
        Logger.error('Failed to update session error state', error: updateError);
      }
    }
  }

  /// Transcribe audio data
  Future<String> _transcribeAudio(String audioData) async {
    try {
      Logger.info('Transcribing audio data');
      return await _aiAnalysisRepository.transcribeAudio(audioData);
    } catch (e) {
      Logger.error('Failed to transcribe audio', error: e);
      rethrow;
    }
  }

  /// Analyze session and get feedback
  Future<AnalysisResult> _analyzeSession({
    required String transcript,
    required PracticeMode mode,
    required DifficultyLevel difficulty,
    String? topic,
  }) async {
    try {
      Logger.info('Analyzing session transcript');
      return await _aiAnalysisRepository.analyzeRhetoric(
        transcript,
        difficulty,
        mode,
        topic,
      );
    } catch (e) {
      Logger.error('Failed to analyze session', error: e);
      rethrow;
    }
  }

  /// Generate unique session ID
  String _generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    return 'session_${timestamp}_$random';
  }
}

/// Session statistics
class SessionStatistics {
  final int totalSessions;
  final int completedSessions;
  final double averageScore;
  final int thisWeekSessions;

  const SessionStatistics({
    required this.totalSessions,
    required this.completedSessions,
    required this.averageScore,
    required this.thisWeekSessions,
  });

  @override
  String toString() {
    return 'SessionStatistics(total: $totalSessions, completed: $completedSessions, avgScore: $averageScore, thisWeek: $thisWeekSessions)';
  }
}

/// Provider for practice session service
@riverpod
PracticeSessionService practiceSessionService(PracticeSessionServiceRef ref) {
  final sessionRepository = ref.watch(sessionRepositoryProvider);
  final aiAnalysisRepository = ref.watch(aiAnalysisRepositoryProvider);
  final audioRecordingRepository = ref.watch(audioRecordingRepositoryProvider);

  return PracticeSessionService(
    sessionRepository: sessionRepository,
    aiAnalysisRepository: aiAnalysisRepository,
    audioRecordingRepository: audioRecordingRepository,
  );
}