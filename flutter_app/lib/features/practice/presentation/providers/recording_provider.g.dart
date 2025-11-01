// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recording_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$audioRecordingRepositoryHash() =>
    r'8f3331d94db09728338dea3f3859f2e2b018d0ff';

/// Provider for the audio recording repository
///
/// Copied from [audioRecordingRepository].
@ProviderFor(audioRecordingRepository)
final audioRecordingRepositoryProvider =
    AutoDisposeProvider<AudioRecordingRepository>.internal(
  audioRecordingRepository,
  name: r'audioRecordingRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$audioRecordingRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AudioRecordingRepositoryRef
    = AutoDisposeProviderRef<AudioRecordingRepository>;
String _$recordingNotifierHash() => r'7d2dd5590597f5b7fff082b3020557c756017bf0';

/// Provider for recording state management
///
/// Copied from [RecordingNotifier].
@ProviderFor(RecordingNotifier)
final recordingNotifierProvider =
    AutoDisposeNotifierProvider<RecordingNotifier, RecordingState>.internal(
  RecordingNotifier.new,
  name: r'recordingNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recordingNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RecordingNotifier = AutoDisposeNotifier<RecordingState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
