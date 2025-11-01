// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'results_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sessionHash() => r'c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2';

/// Provider for fetching a specific practice session by ID
///
/// Copied from [session].
@ProviderFor(session)
final sessionProvider = AutoDisposeFutureProviderFamily<PracticeSession?, String>.internal(
  session,
  name: r'sessionProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$sessionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SessionRef = AutoDisposeFutureProviderRef<PracticeSession?>;

String _$sessionAnalysisStatusHash() => r'd4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3';

/// Provider for session analysis status
///
/// Copied from [sessionAnalysisStatus].
@ProviderFor(sessionAnalysisStatus)
final sessionAnalysisStatusProvider =
    AutoDisposeFutureProviderFamily<SessionAnalysisStatus, String>.internal(
  sessionAnalysisStatus,
  name: r'sessionAnalysisStatusProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionAnalysisStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SessionAnalysisStatusRef = AutoDisposeFutureProviderRef<SessionAnalysisStatus>;

String _$canShareSessionHash() => r'e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4';

/// Provider for checking if a session can be shared
///
/// Copied from [canShareSession].
@ProviderFor(canShareSession)
final canShareSessionProvider = AutoDisposeProviderFamily<bool, String>.internal(
  canShareSession,
  name: r'canShareSessionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$canShareSessionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CanShareSessionRef = AutoDisposeProviderRef<bool>;

String _$sessionSharingDataHash() => r'f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1v2w3x4y5';

/// Provider for session sharing data
///
/// Copied from [sessionSharingData].
@ProviderFor(sessionSharingData)
final sessionSharingDataProvider =
    AutoDisposeFutureProviderFamily<SessionSharingData?, String>.internal(
  sessionSharingData,
  name: r'sessionSharingDataProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionSharingDataHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SessionSharingDataRef = AutoDisposeFutureProviderRef<SessionSharingData?>;