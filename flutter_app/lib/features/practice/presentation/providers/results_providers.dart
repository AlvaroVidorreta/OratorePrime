import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/practice_session.dart';
import '../../data/services/practice_session_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/app_service_locator.dart';

part 'results_providers.g.dart';

/// Provider for fetching a specific practice session by ID
@riverpod
Future<PracticeSession?> session(SessionRef ref, String sessionId) async {
  try {
    Logger.info('Fetching session: $sessionId');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final session = await practiceService.getSession(sessionId);
    
    if (session == null) {
      Logger.warning('Session not found: $sessionId');
    } else {
      Logger.info('Session loaded successfully: $sessionId');
    }
    
    return session;
  } catch (e) {
    Logger.error('Failed to fetch session $sessionId', error: e);
    rethrow;
  }
}

/// Provider for session analysis status
@riverpod
Future<SessionAnalysisStatus> sessionAnalysisStatus(
  SessionAnalysisStatusRef ref,
  String sessionId,
) async {
  try {
    final session = await ref.watch(sessionProvider(sessionId).future);
    
    if (session == null) {
      return SessionAnalysisStatus.notFound;
    }
    
    if (session.transcript == null) {
      return SessionAnalysisStatus.noTranscript;
    }
    
    if (session.feedback == null) {
      return SessionAnalysisStatus.noFeedback;
    }
    
    return SessionAnalysisStatus.completed;
  } catch (e) {
    Logger.error('Failed to get session analysis status for $sessionId', error: e);
    return SessionAnalysisStatus.error;
  }
}

/// Provider for checking if a session can be shared
@riverpod
bool canShareSession(CanShareSessionRef ref, String sessionId) {
  final sessionAsync = ref.watch(sessionProvider(sessionId));
  
  return sessionAsync.when(
    data: (session) => session?.isCompleted == true,
    loading: () => false,
    error: (_, __) => false,
  );
}

/// Provider for session sharing data
@riverpod
Future<SessionSharingData?> sessionSharingData(
  SessionSharingDataRef ref,
  String sessionId,
) async {
  try {
    final session = await ref.watch(sessionProvider(sessionId).future);
    
    if (session == null || !session.isCompleted) {
      return null;
    }
    
    return SessionSharingData(
      sessionId: session.id,
      mode: session.mode.title,
      score: session.feedback?.overallScore ?? 0,
      date: session.createdAt,
      topic: session.topic,
    );
  } catch (e) {
    Logger.error('Failed to prepare session sharing data for $sessionId', error: e);
    return null;
  }
}

/// Status of session analysis
enum SessionAnalysisStatus {
  completed,
  noTranscript,
  noFeedback,
  notFound,
  error,
}

/// Data for sharing a session
class SessionSharingData {
  final String sessionId;
  final String mode;
  final int score;
  final DateTime date;
  final String? topic;

  const SessionSharingData({
    required this.sessionId,
    required this.mode,
    required this.score,
    required this.date,
    this.topic,
  });

  String get shareText {
    final topicText = topic != null ? ' sobre "$topic"' : '';
    return '¡Acabo de completar una práctica de $mode$topicText en Oratore y obtuve $score puntos! 🎤✨';
  }

  @override
  String toString() {
    return 'SessionSharingData(sessionId: $sessionId, mode: $mode, score: $score, date: $date, topic: $topic)';
  }
}