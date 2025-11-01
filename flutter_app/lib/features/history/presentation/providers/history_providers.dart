import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/practice_session.dart';
import '../../../../shared/models/enums.dart';
import '../../../practice/data/services/practice_session_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/app_service_locator.dart';

part 'history_providers.g.dart';

/// Provider for all practice sessions
@riverpod
Future<List<PracticeSession>> allSessions(AllSessionsRef ref) async {
  try {
    Logger.info('Loading all practice sessions');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final sessions = await practiceService.getAllSessions();
    
    Logger.info('Loaded ${sessions.length} practice sessions');
    return sessions;
  } catch (e) {
    Logger.error('Failed to load all sessions', error: e);
    return [];
  }
}

/// Provider for completed sessions only
@riverpod
Future<List<PracticeSession>> completedSessions(CompletedSessionsRef ref) async {
  try {
    Logger.info('Loading completed practice sessions');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final sessions = await practiceService.getCompletedSessions();
    
    Logger.info('Loaded ${sessions.length} completed practice sessions');
    return sessions;
  } catch (e) {
    Logger.error('Failed to load completed sessions', error: e);
    return [];
  }
}

/// Provider for filtered sessions by mode
@riverpod
Future<List<PracticeSession>> sessionsByMode(
  SessionsByModeRef ref,
  PracticeMode? mode,
) async {
  try {
    final practiceService = ref.watch(practiceSessionServiceProvider);
    
    if (mode == null) {
      return await practiceService.getAllSessions();
    }
    
    Logger.info('Loading sessions for mode: ${mode.value}');
    final sessions = await practiceService.getAllSessions();
    final filteredSessions = sessions.where((s) => s.mode == mode).toList();
    
    Logger.info('Loaded ${filteredSessions.length} sessions for mode: ${mode.value}');
    return filteredSessions;
  } catch (e) {
    Logger.error('Failed to load sessions by mode', error: e);
    return [];
  }
}

/// Provider for filtered sessions by difficulty
@riverpod
Future<List<PracticeSession>> sessionsByDifficulty(
  SessionsByDifficultyRef ref,
  DifficultyLevel? difficulty,
) async {
  try {
    final practiceService = ref.watch(practiceSessionServiceProvider);
    
    if (difficulty == null) {
      return await practiceService.getAllSessions();
    }
    
    Logger.info('Loading sessions for difficulty: ${difficulty.value}');
    final sessions = await practiceService.getAllSessions();
    final filteredSessions = sessions.where((s) => s.difficulty == difficulty).toList();
    
    Logger.info('Loaded ${filteredSessions.length} sessions for difficulty: ${difficulty.value}');
    return filteredSessions;
  } catch (e) {
    Logger.error('Failed to load sessions by difficulty', error: e);
    return [];
  }
}

/// Provider for searching sessions
@riverpod
Future<List<PracticeSession>> searchSessions(
  SearchSessionsRef ref,
  String query,
) async {
  try {
    if (query.trim().isEmpty) {
      return [];
    }
    
    Logger.info('Searching sessions with query: $query');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final sessions = await practiceService.searchSessions(query);
    
    Logger.info('Found ${sessions.length} sessions matching query: $query');
    return sessions;
  } catch (e) {
    Logger.error('Failed to search sessions', error: e);
    return [];
  }
}

/// Provider for session deletion
@riverpod
class SessionDeletionNotifier extends _$SessionDeletionNotifier {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// Delete a single session
  Future<void> deleteSession(String sessionId) async {
    state = const AsyncValue.loading();
    
    try {
      Logger.info('Deleting session: $sessionId');
      
      final practiceService = ref.read(practiceSessionServiceProvider);
      await practiceService.deleteSession(sessionId);
      
      // Refresh related providers
      ref.invalidate(allSessionsProvider);
      ref.invalidate(completedSessionsProvider);
      
      state = const AsyncValue.data(null);
      Logger.info('Session deleted successfully: $sessionId');
    } catch (e) {
      Logger.error('Failed to delete session $sessionId', error: e);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  /// Delete multiple sessions
  Future<void> deleteSessions(List<String> sessionIds) async {
    state = const AsyncValue.loading();
    
    try {
      Logger.info('Deleting ${sessionIds.length} sessions');
      
      final practiceService = ref.read(practiceSessionServiceProvider);
      
      // Delete sessions one by one (could be optimized with batch delete)
      for (final sessionId in sessionIds) {
        await practiceService.deleteSession(sessionId);
      }
      
      // Refresh related providers
      ref.invalidate(allSessionsProvider);
      ref.invalidate(completedSessionsProvider);
      
      state = const AsyncValue.data(null);
      Logger.info('${sessionIds.length} sessions deleted successfully');
    } catch (e) {
      Logger.error('Failed to delete sessions', error: e);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  /// Delete all sessions
  Future<void> deleteAllSessions() async {
    state = const AsyncValue.loading();
    
    try {
      Logger.info('Deleting all sessions');
      
      final practiceService = ref.read(practiceSessionServiceProvider);
      await practiceService.deleteAllSessions();
      
      // Refresh related providers
      ref.invalidate(allSessionsProvider);
      ref.invalidate(completedSessionsProvider);
      
      state = const AsyncValue.data(null);
      Logger.info('All sessions deleted successfully');
    } catch (e) {
      Logger.error('Failed to delete all sessions', error: e);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }
}

/// Provider for history filters
final historyFiltersProvider = StateProvider<HistoryFilters>((ref) {
  return const HistoryFilters();
});

/// History filter configuration
class HistoryFilters {
  final PracticeMode? mode;
  final DifficultyLevel? difficulty;
  final bool completedOnly;
  final String searchQuery;
  final HistorySortBy sortBy;
  final bool ascending;

  const HistoryFilters({
    this.mode,
    this.difficulty,
    this.completedOnly = false,
    this.searchQuery = '',
    this.sortBy = HistorySortBy.date,
    this.ascending = false,
  });

  HistoryFilters copyWith({
    PracticeMode? mode,
    DifficultyLevel? difficulty,
    bool? completedOnly,
    String? searchQuery,
    HistorySortBy? sortBy,
    bool? ascending,
  }) {
    return HistoryFilters(
      mode: mode ?? this.mode,
      difficulty: difficulty ?? this.difficulty,
      completedOnly: completedOnly ?? this.completedOnly,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }

  bool get hasActiveFilters {
    return mode != null ||
        difficulty != null ||
        completedOnly ||
        searchQuery.isNotEmpty;
  }

  @override
  String toString() {
    return 'HistoryFilters(mode: $mode, difficulty: $difficulty, completedOnly: $completedOnly, searchQuery: $searchQuery, sortBy: $sortBy, ascending: $ascending)';
  }
}

/// Sort options for history
enum HistorySortBy {
  date,
  score,
  mode,
  difficulty,
}

extension HistorySortByExtension on HistorySortBy {
  String get label {
    switch (this) {
      case HistorySortBy.date:
        return 'Fecha';
      case HistorySortBy.score:
        return 'Puntuación';
      case HistorySortBy.mode:
        return 'Modo';
      case HistorySortBy.difficulty:
        return 'Dificultad';
    }
  }
}