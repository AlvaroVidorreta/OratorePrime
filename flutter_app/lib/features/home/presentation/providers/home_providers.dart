import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/enums.dart';
import '../../../../shared/models/practice_session.dart';
import '../../../practice/data/services/practice_session_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/app_service_locator.dart';

part 'home_providers.g.dart';

/// Provider for the currently selected practice mode
final selectedPracticeModeProvider = StateProvider<PracticeMode?>((ref) => null);

/// Provider for recent practice sessions (last 5)
@riverpod
Future<List<PracticeSession>> recentSessions(RecentSessionsRef ref) async {
  try {
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final sessions = await practiceService.getRecentSessions(limit: 5);
    
    Logger.info('Loaded ${sessions.length} recent sessions');
    return sessions;
  } catch (e) {
    Logger.error('Failed to load recent sessions', error: e);
    return [];
  }
}

/// Provider for session statistics
@riverpod
Future<SessionStatistics> sessionStatistics(SessionStatisticsRef ref) async {
  try {
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final stats = await practiceService.getSessionStatistics();
    
    Logger.info('Calculated session statistics: $stats');
    return stats;
  } catch (e) {
    Logger.error('Failed to calculate session statistics', error: e);
    return const SessionStatistics(
      totalSessions: 0,
      completedSessions: 0,
      averageScore: 0.0,
      thisWeekSessions: 0,
    );
  }
}

/// Statistics about practice sessions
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