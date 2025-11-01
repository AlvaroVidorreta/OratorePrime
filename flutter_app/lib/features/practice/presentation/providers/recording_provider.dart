import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/audio_recording_repository.dart';
import '../../data/flutter_sound_recording_repository.dart';
import '../../data/audio_processor.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/logger.dart';

part 'recording_provider.g.dart';

/// Provider for the audio recording repository
@riverpod
AudioRecordingRepository audioRecordingRepository(AudioRecordingRepositoryRef ref) {
  return FlutterSoundRecordingRepository();
}

/// Provider for recording state management
@riverpod
class RecordingNotifier extends _$RecordingNotifier {
  AudioRecordingRepository? _repository;
  StreamSubscription<RecordingState>? _stateSubscription;
  Timer? _sessionTimer;
  Duration? _maxDuration;

  @override
  RecordingState build() {
    _repository = ref.watch(audioRecordingRepositoryProvider);
    _listenToRecordingState();
    
    // Clean up when provider is disposed
    ref.onDispose(() {
      _cleanup();
    });

    return RecordingState(
      status: RecordingStatus.idle,
      duration: Duration.zero,
      timestamp: DateTime.now(),
    );
  }

  /// Listen to recording state changes from the repository
  void _listenToRecordingState() {
    _stateSubscription?.cancel();
    _stateSubscription = _repository?.recordingStream.listen(
      (recordingState) {
        Logger.audio('Recording state updated: ${recordingState.status}');
        state = recordingState;
      },
      onError: (error) {
        Logger.error('Recording state stream error', error: error);
        state = state.copyWith(
          status: RecordingStatus.error,
          errorMessage: error.toString(),
          timestamp: DateTime.now(),
        );
      },
    );
  }

  /// Start recording with optional maximum duration
  Future<void> startRecording({Duration? maxDuration}) async {
    try {
      Logger.audio('Starting recording session', event: 'START');
      
      if (_repository == null) {
        throw const AudioRecordingException(
          'Recording repository not initialized',
          AudioRecordingErrorType.deviceNotAvailable,
        );
      }

      _maxDuration = maxDuration;
      
      // Start the recording
      await _repository!.startRecording();
      
      // Start session timer if max duration is specified
      if (maxDuration != null) {
        _startSessionTimer(maxDuration);
      }

      Logger.audio('Recording session started successfully');
    } catch (e) {
      Logger.error('Failed to start recording session', error: e);
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
      );
      rethrow;
    }
  }

  /// Stop recording and return the audio data
  Future<String?> stopRecording() async {
    try {
      Logger.audio('Stopping recording session', event: 'STOP');
      
      if (_repository == null) {
        throw const AudioRecordingException(
          'Recording repository not initialized',
          AudioRecordingErrorType.deviceNotAvailable,
        );
      }

      _stopSessionTimer();
      
      final audioData = await _repository!.stopRecording();
      
      Logger.audio('Recording session stopped successfully');
      return audioData;
    } catch (e) {
      Logger.error('Failed to stop recording session', error: e);
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
      );
      rethrow;
    }
  }

  /// Pause the current recording
  Future<void> pauseRecording() async {
    try {
      Logger.audio('Pausing recording session', event: 'PAUSE');
      
      if (_repository == null) {
        throw const AudioRecordingException(
          'Recording repository not initialized',
          AudioRecordingErrorType.deviceNotAvailable,
        );
      }

      await _repository!.pauseRecording();
      _stopSessionTimer();
      
      Logger.audio('Recording session paused successfully');
    } catch (e) {
      Logger.error('Failed to pause recording session', error: e);
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
      );
      rethrow;
    }
  }

  /// Resume a paused recording
  Future<void> resumeRecording() async {
    try {
      Logger.audio('Resuming recording session', event: 'RESUME');
      
      if (_repository == null) {
        throw const AudioRecordingException(
          'Recording repository not initialized',
          AudioRecordingErrorType.deviceNotAvailable,
        );
      }

      await _repository!.resumeRecording();
      
      // Restart session timer with remaining time
      if (_maxDuration != null) {
        final remainingTime = _maxDuration! - state.duration;
        if (remainingTime > Duration.zero) {
          _startSessionTimer(remainingTime);
        }
      }
      
      Logger.audio('Recording session resumed successfully');
    } catch (e) {
      Logger.error('Failed to resume recording session', error: e);
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
      );
      rethrow;
    }
  }

  /// Cancel the current recording
  Future<void> cancelRecording() async {
    try {
      Logger.audio('Cancelling recording session', event: 'CANCEL');
      
      if (_repository == null) {
        return;
      }

      _stopSessionTimer();
      await _repository!.cancelRecording();
      
      Logger.audio('Recording session cancelled successfully');
    } catch (e) {
      Logger.error('Failed to cancel recording session', error: e);
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: e.toString(),
        timestamp: DateTime.now(),
      );
    }
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    try {
      if (_repository == null) return false;
      return await _repository!.hasPermission();
    } catch (e) {
      Logger.error('Failed to check recording permission', error: e);
      return false;
    }
  }

  /// Request microphone permission
  Future<bool> requestPermission() async {
    try {
      if (_repository == null) return false;
      return await _repository!.requestPermission();
    } catch (e) {
      Logger.error('Failed to request recording permission', error: e);
      return false;
    }
  }

  /// Start session timer for automatic stop
  void _startSessionTimer(Duration duration) {
    _stopSessionTimer();
    
    Logger.audio('Starting session timer for ${duration.inSeconds} seconds');
    _sessionTimer = Timer(duration, () {
      Logger.audio('Session timer expired, stopping recording');
      stopRecording();
    });
  }

  /// Stop session timer
  void _stopSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  /// Clean up resources
  void _cleanup() {
    Logger.audio('Cleaning up recording provider');
    _stopSessionTimer();
    _stateSubscription?.cancel();
    _repository?.dispose();
  }

  /// Get current recording status
  RecordingStatus get status => state.status;

  /// Get current recording duration
  Duration get duration => state.duration;

  /// Check if currently recording
  bool get isRecording => state.status == RecordingStatus.recording;

  /// Check if currently paused
  bool get isPaused => state.status == RecordingStatus.paused;

  /// Check if recording is active (recording or paused)
  bool get isActive => isRecording || isPaused;

  /// Check if there's an error
  bool get hasError => state.status == RecordingStatus.error;

  /// Get error message if any
  String? get errorMessage => state.errorMessage;

  /// Get remaining time if max duration is set
  Duration? get remainingTime {
    if (_maxDuration == null) return null;
    final remaining = _maxDuration! - state.duration;
    return remaining > Duration.zero ? remaining : Duration.zero;
  }

  /// Get progress percentage if max duration is set
  double? get progress {
    if (_maxDuration == null) return null;
    return (state.duration.inMilliseconds / _maxDuration!.inMilliseconds).clamp(0.0, 1.0);
  }
}