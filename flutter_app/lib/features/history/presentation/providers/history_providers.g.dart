// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredSessionsHash() => r'g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6';

/// Provider for filtered sessions based on current filter and search
///
/// Copied from [filteredSessions].
@ProviderFor(filteredSessions)
final filteredSessionsProvider =
    AutoDisposeFutureProviderFamily<List<PracticeSession>, HistoryFilter>.internal(
  filteredSessions,
  name: r'filteredSessionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredSessionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FilteredSessionsRef = AutoDisposeFutureProviderRef<List<PracticeSession>>;

String _$sessionCountByModeHash() => r'h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7';

/// Provider for session statistics by mode
///
/// Copied from [sessionCountByMode].
@ProviderFor(sessionCountByMode)
final sessionCountByModeProvider =
    AutoDisposeFutureProvider<Map<PracticeMode, int>>.internal(
  sessionCountByMode,
  name: r'sessionCountByModeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionCountByModeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SessionCountByModeRef = AutoDisposeFutureProviderRef<Map<PracticeMode, int>>;

String _$averageScoresByDifficultyHash() => r'i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8';

/// Provider for session statistics by difficulty
///
/// Copied from [averageScoresByDifficulty].
@ProviderFor(averageScoresByDifficulty)
final averageScoresByDifficultyProvider =
    AutoDisposeFutureProvider<Map<DifficultyLevel, double>>.internal(
  averageScoresByDifficulty,
  name: r'averageScoresByDifficultyProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$averageScoresByDifficultyHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef AverageScoresByDifficultyRef = AutoDisposeFutureProviderRef<Map<DifficultyLevel, double>>;

String _$searchSuggestionsHash() => r'j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9';

/// Provider for search suggestions based on session data
///
/// Copied from [searchSuggestions].
@ProviderFor(searchSuggestions)
final searchSuggestionsProvider =
    AutoDisposeFutureProvider<List<String>>.internal(
  searchSuggestions,
  name: r'searchSuggestionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$searchSuggestionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SearchSuggestionsRef = AutoDisposeFutureProviderRef<List<String>>;

String _$historySummaryHash() => r'k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0';

/// Provider for history summary statistics
///
/// Copied from [historySummary].
@ProviderFor(historySummary)
final historySummaryProvider =
    AutoDisposeFutureProvider<HistorySummary>.internal(
  historySummary,
  name: r'historySummaryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$historySummaryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef HistorySummaryRef = AutoDisposeFutureProviderRef<HistorySummary>;

String _$historyActionsHash() => r'l2m3n4o5p6q7r8s9t0u1v2w3x4y5z6a7b8c9d0e1';

/// Provider for history actions (delete, export, etc.)
///
/// Copied from [HistoryActions].
@ProviderFor(HistoryActions)
final historyActionsProvider =
    AutoDisposeNotifierProvider<HistoryActions, void>.internal(
  HistoryActions.new,
  name: r'historyActionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$historyActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$HistoryActions = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member