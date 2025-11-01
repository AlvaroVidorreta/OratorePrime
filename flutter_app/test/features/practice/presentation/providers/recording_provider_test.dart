import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:oratore/features/practice/data/audio_recording_repository.dart';
import 'package:oratore/features/practice/presentation/providers/recording_provider.dart';
import 'package:oratore/core/errors/exceptions.dart';

/// Mock implementation for testing
class MockAudioRecordingRepository extends Mock implements AudioRecordingRepository {
  final StreamController<RecordingState> _stateController = StreamController<RecordingState>.broadcast();
  RecordingStatus _currentStatus = RecordingStatus.idle;
  Duration _currentDuration = Duration.zero;
  bool _hasPermission = true;

  @override
  Stream<RecordingState> get recordingStream => _stateController.stream;

  @override
  bool get isRecording => _currentStatus == RecordingStatus.recording;

  @override
  bool get isPaused => _currentStatus == RecordingStatus.paused;

  @override
  Duration get currentDuration => _currentDuration;

  void _updateState(RecordingStatus status, {String? errorMessage}) {
    _currentStatus = status;
    final state = RecordingState(
      status: status,
      duration: _currentDuration,
      errorMessage: errorMessage,
      timestamp: DateTime.now(),
    );
    _stateController.add(state);
  }

  @override
  Future<void> startRecording() async {
    if (!_hasPermission) {
      throw const PermissionException(
        'Microphone permission denied',
        PermissionType.microphone,
      );
    }
    _updateState(RecordingStatus.recording);
  }

  @override
  Future<String> stopRecording() async {
    if (_currentStatus != RecordingStatus.recording && _currentStatus != RecordingStatus.paused) {
      throw const AudioRecordingException(
        'No active recording to stop',
        AudioRecordingErrorType.recordingFailed,
      );
    }
    _updateState(RecordingStatus.completed);
    return 'mock-base64-audio-data';
  }

  @override
  Future<void> pauseRecording() async {
    if (_currentStatus != RecordingStatus.recording) {
      throw const AudioRecordingException(
        'No active recording to pause',
        AudioRecordingErrorType.recordingFailed,
      );
    }
    _updateState(RecordingStatus.paused);
  }

  @override
  Future<void> resumeRecording() async {
    if (_currentStatus != RecordingStatus.paused) {
      throw const AudioRecordingException(
        'No paused recording to resume',
        AudioRecordingErrorType.recordingFailed,
      );
    }
    _updateState(RecordingStatus.recording);
  }

  @override
  Future<void> cancelRecording() async {
    _updateState(RecordingStatus.idle);
  }

  @override
  Future<bool> hasPermission() async => _hasPermission;

  @override
  Future<bool> requestPermission() async {
    _hasPermission = true;
    return true;
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }

  // Test helpers
  void setPermission(bool hasPermission) => _hasPermission = hasPermission;
  void setDuration(Duration duration) => _currentDuration = duration;
  void simulateError(String errorMessage) => _updateState(RecordingStatus.error, errorMessage: errorMessage);
}

void main() {
  group('RecordingNotifier', () {
    late ProviderContainer container;
    late MockAudioRecordingRepository mockRepository;

    setUp(() {
      mockRepository = MockAudioRecordingRepository();
      container = ProviderContainer(
        overrides: [
          audioRecordingRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
      mockRepository.dispose();
    });

    group('Initial State', () {
      test('should start with idle status', () {
        // Act
        final state = container.read(recordingNotifierProvider);

        // Assert
        expect(state.status, equals(RecordingStatus.idle));
        expect(state.duration, equals(Duration.zero));
        expect(state.errorMessage, isNull);
      });

      test('should have correct initial properties', () {
        // Act
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Assert
        expect(notifier.isRecording, isFalse);
        expect(notifier.isPaused, isFalse);
        expect(notifier.isActive, isFalse);
        expect(notifier.hasError, isFalse);
        expect(notifier.errorMessage, isNull);
      });
    });

    group('Recording Operations', () {
      test('should call repository methods correctly', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act & Assert - Test that methods are called without errors
        await notifier.startRecording();
        expect(mockRepository.isRecording, isTrue);

        await notifier.pauseRecording();
        expect(mockRepository.isPaused, isTrue);

        await notifier.resumeRecording();
        expect(mockRepository.isRecording, isTrue);

        final audioData = await notifier.stopRecording();
        expect(audioData, equals('mock-base64-audio-data'));
      });

      test('should handle max duration correctly', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        const maxDuration = Duration(minutes: 5);

        // Act
        await notifier.startRecording(maxDuration: maxDuration);

        // Assert - Test that duration tracking is set up
        expect(notifier.remainingTime, isNotNull);
        expect(notifier.progress, isNotNull);
      });

      test('should cancel recording successfully', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        await notifier.startRecording();

        // Act
        await notifier.cancelRecording();

        // Assert
        expect(mockRepository.isRecording, isFalse);
        expect(mockRepository.isPaused, isFalse);
      });
    });

    group('Permission Management', () {
      test('should check permission successfully', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        mockRepository.setPermission(true);

        // Act
        final hasPermission = await notifier.hasPermission();

        // Assert
        expect(hasPermission, isTrue);
      });

      test('should request permission successfully', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        mockRepository.setPermission(false);

        // Act
        final granted = await notifier.requestPermission();

        // Assert
        expect(granted, isTrue);
      });

      test('should handle permission denied during recording start', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        mockRepository.setPermission(false);

        // Act & Assert
        expect(
          () => notifier.startRecording(),
          throwsA(isA<PermissionException>()),
        );
      });
    });

    group('Error Handling', () {
      test('should handle stop recording without active recording', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act & Assert
        expect(
          () => notifier.stopRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should handle pause recording without active recording', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act & Assert
        expect(
          () => notifier.pauseRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should handle resume recording without paused recording', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act & Assert
        expect(
          () => notifier.resumeRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });
    });

    group('Progress Tracking', () {
      test('should calculate remaining time correctly', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        const maxDuration = Duration(minutes: 5);
        mockRepository.setDuration(const Duration(minutes: 2));

        // Act
        await notifier.startRecording(maxDuration: maxDuration);

        // Assert
        final remainingTime = notifier.remainingTime;
        expect(remainingTime, equals(const Duration(minutes: 3)));
      });

      test('should calculate progress correctly', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);
        const maxDuration = Duration(minutes: 10);
        mockRepository.setDuration(const Duration(minutes: 2));

        // Act
        await notifier.startRecording(maxDuration: maxDuration);

        // Assert
        final progress = notifier.progress;
        expect(progress, equals(0.2)); // 2/10 = 0.2
      });

      test('should return null for remaining time without max duration', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act
        await notifier.startRecording();

        // Assert
        expect(notifier.remainingTime, isNull);
        expect(notifier.progress, isNull);
      });
    });

    group('State Properties', () {
      test('should provide correct state properties', () async {
        // Arrange
        final notifier = container.read(recordingNotifierProvider.notifier);

        // Act & Assert - Initial state
        expect(notifier.isRecording, isFalse);
        expect(notifier.isPaused, isFalse);
        expect(notifier.isActive, isFalse);
        expect(notifier.hasError, isFalse);

        // Start recording
        await notifier.startRecording();
        expect(notifier.isRecording, isTrue);
        expect(notifier.isActive, isTrue);
      });
    });
  });
}