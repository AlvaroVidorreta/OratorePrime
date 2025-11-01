import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:oratore/features/practice/data/audio_recording_repository.dart';
import 'package:oratore/core/errors/exceptions.dart';

/// Mock implementation of AudioRecordingRepository for testing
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
  Future<bool> hasPermission() async {
    return _hasPermission;
  }

  @override
  Future<bool> requestPermission() async {
    _hasPermission = true;
    return true;
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }

  // Test helper methods
  void setPermission(bool hasPermission) {
    _hasPermission = hasPermission;
  }

  void setDuration(Duration duration) {
    _currentDuration = duration;
  }

  void simulateError(String errorMessage) {
    _updateState(RecordingStatus.error, errorMessage: errorMessage);
  }
}

void main() {
  group('AudioRecordingRepository', () {
    late MockAudioRecordingRepository repository;

    setUp(() {
      repository = MockAudioRecordingRepository();
    });

    tearDown(() async {
      await repository.dispose();
    });

    group('Recording State Management', () {
      test('should start with idle status', () {
        expect(repository.isRecording, isFalse);
        expect(repository.isPaused, isFalse);
        expect(repository.currentDuration, equals(Duration.zero));
      });

      test('should emit recording state when starting recording', () async {
        // Arrange
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        await repository.startRecording();

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.length, equals(1));
        expect(states.first.status, equals(RecordingStatus.recording));
        expect(repository.isRecording, isTrue);
      });

      test('should emit paused state when pausing recording', () async {
        // Arrange
        await repository.startRecording();
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        await repository.pauseRecording();

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.last.status, equals(RecordingStatus.paused));
        expect(repository.isPaused, isTrue);
        expect(repository.isRecording, isFalse);
      });

      test('should emit recording state when resuming recording', () async {
        // Arrange
        await repository.startRecording();
        await repository.pauseRecording();
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        await repository.resumeRecording();

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.last.status, equals(RecordingStatus.recording));
        expect(repository.isRecording, isTrue);
        expect(repository.isPaused, isFalse);
      });

      test('should emit completed state when stopping recording', () async {
        // Arrange
        await repository.startRecording();
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        final audioData = await repository.stopRecording();

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.last.status, equals(RecordingStatus.completed));
        expect(audioData, equals('mock-base64-audio-data'));
        expect(repository.isRecording, isFalse);
      });

      test('should emit idle state when cancelling recording', () async {
        // Arrange
        await repository.startRecording();
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        await repository.cancelRecording();

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.last.status, equals(RecordingStatus.idle));
        expect(repository.isRecording, isFalse);
      });
    });

    group('Error Handling', () {
      test('should throw PermissionException when starting without permission', () async {
        // Arrange
        repository.setPermission(false);

        // Act & Assert
        expect(
          () => repository.startRecording(),
          throwsA(isA<PermissionException>()),
        );
      });

      test('should throw AudioRecordingException when stopping without active recording', () async {
        // Act & Assert
        expect(
          () => repository.stopRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should throw AudioRecordingException when pausing without active recording', () async {
        // Act & Assert
        expect(
          () => repository.pauseRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should throw AudioRecordingException when resuming without paused recording', () async {
        // Act & Assert
        expect(
          () => repository.resumeRecording(),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should emit error state when error occurs', () async {
        // Arrange
        final stateStream = repository.recordingStream;
        final states = <RecordingState>[];
        stateStream.listen(states.add);

        // Act
        repository.simulateError('Test error message');

        // Wait for state to be emitted
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(states.last.status, equals(RecordingStatus.error));
        expect(states.last.errorMessage, equals('Test error message'));
      });
    });

    group('Permission Management', () {
      test('should return true when permission is granted', () async {
        // Arrange
        repository.setPermission(true);

        // Act
        final hasPermission = await repository.hasPermission();

        // Assert
        expect(hasPermission, isTrue);
      });

      test('should return false when permission is denied', () async {
        // Arrange
        repository.setPermission(false);

        // Act
        final hasPermission = await repository.hasPermission();

        // Assert
        expect(hasPermission, isFalse);
      });

      test('should grant permission when requested', () async {
        // Arrange
        repository.setPermission(false);

        // Act
        final granted = await repository.requestPermission();

        // Assert
        expect(granted, isTrue);
        expect(await repository.hasPermission(), isTrue);
      });
    });
  });

  group('RecordingState', () {
    test('should create state with all properties', () {
      // Arrange
      const status = RecordingStatus.recording;
      const duration = Duration(seconds: 30);
      const amplitude = 0.5;
      const errorMessage = 'Test error';
      final timestamp = DateTime.now();

      // Act
      final state = RecordingState(
        status: status,
        duration: duration,
        amplitude: amplitude,
        errorMessage: errorMessage,
        timestamp: timestamp,
      );

      // Assert
      expect(state.status, equals(status));
      expect(state.duration, equals(duration));
      expect(state.amplitude, equals(amplitude));
      expect(state.errorMessage, equals(errorMessage));
      expect(state.timestamp, equals(timestamp));
    });

    test('should create copy with updated properties', () {
      // Arrange
      final originalState = RecordingState(
        status: RecordingStatus.idle,
        duration: Duration.zero,
        timestamp: DateTime.now(),
      );

      // Act
      final updatedState = originalState.copyWith(
        status: RecordingStatus.recording,
        duration: const Duration(seconds: 10),
      );

      // Assert
      expect(updatedState.status, equals(RecordingStatus.recording));
      expect(updatedState.duration, equals(const Duration(seconds: 10)));
      expect(updatedState.timestamp, equals(originalState.timestamp));
    });

    test('should have equality based on all properties', () {
      // Arrange
      final timestamp = DateTime.now();
      final state1 = RecordingState(
        status: RecordingStatus.recording,
        duration: const Duration(seconds: 30),
        timestamp: timestamp,
      );
      final state2 = RecordingState(
        status: RecordingStatus.recording,
        duration: const Duration(seconds: 30),
        timestamp: timestamp,
      );
      final state3 = RecordingState(
        status: RecordingStatus.paused,
        duration: const Duration(seconds: 30),
        timestamp: timestamp,
      );

      // Assert
      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('AudioConfig', () {
    test('should create config with default values', () {
      // Act
      const config = AudioConfig();

      // Assert
      expect(config.sampleRate, equals(44100));
      expect(config.bitRate, equals(128000));
      expect(config.format, equals(AudioFormat.aac));
      expect(config.channels, equals(1));
      expect(config.quality, equals(AudioQuality.high));
    });

    test('should create config with custom values', () {
      // Act
      const config = AudioConfig(
        sampleRate: 48000,
        bitRate: 256000,
        format: AudioFormat.wav,
        channels: 2,
        quality: AudioQuality.veryHigh,
      );

      // Assert
      expect(config.sampleRate, equals(48000));
      expect(config.bitRate, equals(256000));
      expect(config.format, equals(AudioFormat.wav));
      expect(config.channels, equals(2));
      expect(config.quality, equals(AudioQuality.veryHigh));
    });

    test('should convert to map correctly', () {
      // Arrange
      const config = AudioConfig(
        sampleRate: 48000,
        bitRate: 256000,
        format: AudioFormat.wav,
        channels: 2,
        quality: AudioQuality.veryHigh,
      );

      // Act
      final map = config.toMap();

      // Assert
      expect(map['sampleRate'], equals(48000));
      expect(map['bitRate'], equals(256000));
      expect(map['format'], equals('wav'));
      expect(map['channels'], equals(2));
      expect(map['quality'], equals('veryHigh'));
    });
  });
}