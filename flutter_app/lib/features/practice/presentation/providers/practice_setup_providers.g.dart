// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice_setup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isFormValidHash() => r'a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0';

/// Provider that validates if the form is ready to start practice
///
/// Copied from [isFormValid].
@ProviderFor(isFormValid)
final isFormValidProvider = AutoDisposeProvider<bool>.internal(
  isFormValid,
  name: r'isFormValidProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$isFormValidHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef IsFormValidRef = AutoDisposeProviderRef<bool>;

String _$practiceConfigurationHash() => r'b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6q7r8s9t0u1';

/// Provider for practice configuration
///
/// Copied from [practiceConfiguration].
@ProviderFor(practiceConfiguration)
final practiceConfigurationProvider =
    AutoDisposeProvider<PracticeConfiguration?>.internal(
  practiceConfiguration,
  name: r'practiceConfigurationProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$practiceConfigurationHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PracticeConfigurationRef = AutoDisposeProviderRef<PracticeConfiguration?>;