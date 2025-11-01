// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recentSessionsHash() => r'8f5e5c5e5c5e5c5e5c5e5c5e5c5e5c5e5c5e5c5e';

/// Provider for recent practice sessions (last 5)
///
/// Copied from [recentSessions].
@ProviderFor(recentSessions)
final recentSessionsProvider =
    AutoDisposeFutureProvider<List<PracticeSession>>.internal(
  recentSessions,
  name: r'recentSessionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recentSessionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RecentSessionsRef = AutoDisposeFutureProviderRef<List<PracticeSession>>;

String _$sessionStatisticsHash() => r'9f6e6c6e6c6e6c6e6c6e6c6e6c6e6c6e6c6e6c6e';

/// Provider for session statistics
///
/// Copied from [sessionStatistics].
@ProviderFor(sessionStatistics)
final sessionStatisticsProvider =
    AutoDisposeFutureProvider<SessionStatistics>.internal(
  sessionStatistics,
  name: r'sessionStatisticsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionStatisticsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SessionStatisticsRef = AutoDisposeFutureProviderRef<SessionStatistics>;