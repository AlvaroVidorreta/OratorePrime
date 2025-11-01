import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/enums.dart';
import '../../../../shared/models/practice_session.dart';
import '../../data/audio_processor.dart';
import '../../data/services/practice_session_service.dart';
import 'recording_provider.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/app_service_locator.dart';
import '../../../../core/lifecycle/app_lifecycle_manager.dart';
import '../../../../core/persistence/state_persistence_manager.dart';

part 'recording_session_provider.g.dart';

/// Configuration for a recording session
class RecordingSessionConfig {
  final PracticeMode mode;
  final DifficultyLevel difficulty;
  final Duration duration;
  final String? topic;

  const RecordingSessionConfig({
    required this.mode,
    required this.difficulty,
    required this.duration,
    this.topic,
  });

  @override
  String toString() {
    return 'RecordingSessionConfig(mode: $mode, difficulty: $difficulty, duration: $duration, topic: $topic)';
  }
}

/// State for a recording session
class RecordingSessionState {
  final String? sessionId;
  final RecordingSessionConfig? config;
  final RecordingSessionStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? audioData;
  final String? errorMessage;
  final bool isPersisted;

  const RecordingSessionState({
    this.sessionId,
    this.config,
    required this.status,
    this.startTime,
    this.endTime,
    this.audioData,
    this.errorMessage,
    this.isPersisted = false,
  });

  RecordingSessionState copyWith({
    String? sessionId,
    RecordingSessionConfig? config,
    RecordingSessionStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    String? audioData,
    String? errorMessage,
    bool? isPersisted,
  }) {
    return RecordingSessionState(
      sessionId: sessionId ?? this.sessionId,
      config: config ?? this.config,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      audioData: audioData ?? this.audioData,
      errorMessage: errorMessage ?? this.errorMessage,
      isPersisted: isPersisted ?? this.isPersisted,
    );
  }

  Duration? get actualDuration {
    if (startTime == null || endTime == null) return null;
    return endTime!.difference(startTime!);
  }

  bool get isCompleted => status == RecordingSessionStatus.completed;
  bool get hasError => status == RecordingSessionStatus.error;
  bool get isActive => status == RecordingSessionStatus.recording || status == RecordingSessionStatus.paused;

  @override
  String toString() {
    return 'RecordingSessionState(sessionId: $sessionId, status: $status, config: $config, startTime: $startTime, endTime: $endTime, isPersisted: $isPersisted)';
  }
}

/// Status of a recording session
enum RecordingSessionStatus {
  idle,
  preparing,
  recording,
  paused,
  processing,
  completed,
  error,
}

/// Provider for managing recording sessions
@riverpod
class RecordingSessionNotifier extends _$RecordingSessionNotifier {
  PracticeSession? _currentSession;

  @override
  RecordingSessionState build() {
    // Listen to recording state changes
    ref.listen(recordingNotifierProvider, (previous, next) {
      _handleRecordingStateChange(previous, next);
    });

    // Listen to app lifecycle changes
    ref.listen(appLifecycleNotifierProvider, (previous, next) {
      _handleAppLifecycleChange(previous, next);
    });

    // Try to restore session state on initialization
    _restoreSessionState();

    return const RecordingSessionState(
      status: RecordingSessionStatus.idle,
    );
  }

  /// Start a new recording session
  Future<void> startSession(RecordingSessionConfig config) async {
    try {
      Logger.audio('Starting recording session with config: $config', event: 'SESSION_START');
      
      // Update state to preparing
      state = state.copyWith(
        config: config,
        status: RecordingSessionStatus.preparing,
        startTime: DateTime.now(),
        errorMessage: null,
      );

      // Create practice session in database
      final practiceService = ref.read(practiceSessionServiceProvider);
      _currentSession = await practiceService.createSession(
        mode: config.mode,
        duration: SessionDuration.fromDuration(config.duration),
        difficulty: config.difficulty,
        topic: config.topic,
      );

      // Update state with session ID
      state = state.copyWith(
        sessionId: _currentSession!.id,
      );

      // Start recording with the configured duration
      final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
      await recordingNotifier.startRecording(maxDuration: config.duration);
      
      // Update state to recording
      state = state.copyWith(
        status: RecordingSessionStatus.recording,
      );

      Logger.audio('Recording session started successfully: ${_currentSession!.id}');
    } catch (e) {
      Logger.error('Failed to start recording session', error: e);
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Stop the current recording session
  Future<void> stopSession() async {
    try {
      Logger.audio('Stopping recording session: ${state.sessionId}', event: 'SESSION_STOP');
      
      if (!state.isActive || _currentSession == null) {
        Logger.warning('Attempted to stop inactive session');
        return;
      }

      // Update state to processing
      state = state.copyWith(
        status: RecordingSessionStatus.processing,
      );

      // Stop recording and get audio data
      final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
      final audioData = await recordingNotifier.stopRecording();

      if (audioData != null) {
        // Process session in background
        final practiceService = ref.read(practiceSessionServiceProvider);
        practiceService.processSessionInBackground(
          sessionId: _currentSession!.id,
          audioData: audioData,
        );
      }

      // Update state with completion
      state = state.copyWith(
        status: RecordingSessionStatus.completed,
        endTime: DateTime.now(),
        audioData: audioData,
        isPersisted: true,
      );

      // Clear saved session state since session is complete
      _clearSavedSessionState();

      Logger.audio('Recording session completed successfully: ${state.sessionId}');
    } catch (e) {
      Logger.error('Failed to stop recording session', error: e);
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: e.toString(),
        endTime: DateTime.now(),
      );
      rethrow;
    }
  }

  /// Pause the current recording session
  Future<void> pauseSession() async {
    try {
      Logger.audio('Pausing recording session: ${state.sessionId}', event: 'SESSION_PAUSE');
      
      if (state.status != RecordingSessionStatus.recording) {
        Logger.warning('Attempted to pause non-recording session');
        return;
      }

      final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
      await recordingNotifier.pauseRecording();
      
      state = state.copyWith(
        status: RecordingSessionStatus.paused,
      );

      Logger.audio('Recording session paused successfully: ${state.sessionId}');
    } catch (e) {
      Logger.error('Failed to pause recording session', error: e);
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Resume the current recording session
  Future<void> resumeSession() async {
    try {
      Logger.audio('Resuming recording session: ${state.sessionId}', event: 'SESSION_RESUME');
      
      if (state.status != RecordingSessionStatus.paused) {
        Logger.warning('Attempted to resume non-paused session');
        return;
      }

      final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
      await recordingNotifier.resumeRecording();
      
      state = state.copyWith(
        status: RecordingSessionStatus.recording,
      );

      Logger.audio('Recording session resumed successfully: ${state.sessionId}');
    } catch (e) {
      Logger.error('Failed to resume recording session', error: e);
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Cancel the current recording session
  Future<void> cancelSession() async {
    try {
      Logger.audio('Cancelling recording session: ${state.sessionId}', event: 'SESSION_CANCEL');
      
      if (!state.isActive) {
        Logger.warning('Attempted to cancel inactive session');
        return;
      }

      final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
      await recordingNotifier.cancelRecording();

      // Delete the session from database if it was created
      if (_currentSession != null) {
        try {
          final practiceService = ref.read(practiceSessionServiceProvider);
          await practiceService.deleteSession(_currentSession!.id);
        } catch (e) {
          Logger.warning('Failed to delete cancelled session: $e');
        }
      }
      
      // Clear saved session state
      _clearSavedSessionState();
      
      _currentSession = null;
      state = const RecordingSessionState(
        status: RecordingSessionStatus.idle,
      );

      Logger.audio('Recording session cancelled successfully');
    } catch (e) {
      Logger.error('Failed to cancel recording session', error: e);
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Reset the session state
  void resetSession() {
    Logger.audio('Resetting recording session state');
    _clearSavedSessionState();
    _currentSession = null;
    state = const RecordingSessionState(
      status: RecordingSessionStatus.idle,
    );
  }

  /// Handle recording state changes from the recording provider
  void _handleRecordingStateChange(RecordingState? previous, RecordingState current) {
    // Auto-stop session when recording completes
    if (current.status == RecordingStatus.completed && state.isActive) {
      Logger.audio('Recording completed, updating session state');
      state = state.copyWith(
        status: RecordingSessionStatus.completed,
        endTime: DateTime.now(),
      );
    }
    
    // Handle recording errors
    if (current.status == RecordingStatus.error && state.isActive) {
      Logger.audio('Recording error detected, updating session state');
      state = state.copyWith(
        status: RecordingSessionStatus.error,
        errorMessage: current.errorMessage,
        endTime: DateTime.now(),
      );
    }
  }

  /// Generate a unique session ID
  String _generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'session_$timestamp';
  }

  /// Get the current recording duration from the recording provider
  Duration get currentDuration {
    final recordingState = ref.read(recordingNotifierProvider);
    return recordingState.duration;
  }

  /// Get the remaining time for the current session
  Duration? get remainingTime {
    if (state.config == null) return null;
    final elapsed = currentDuration;
    final total = state.config!.duration;
    final remaining = total - elapsed;
    return remaining > Duration.zero ? remaining : Duration.zero;
  }

  /// Get the progress percentage for the current session
  double? get progress {
    if (state.config == null) return null;
    final elapsed = currentDuration;
    final total = state.config!.duration;
    return (elapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  /// Check if the session can be started
  bool get canStart => state.status == RecordingSessionStatus.idle;

  /// Check if the session can be paused
  bool get canPause => state.status == RecordingSessionStatus.recording;

  /// Check if the session can be resumed
  bool get canResume => state.status == RecordingSessionStatus.paused;

  /// Check if the session can be stopped
  bool get canStop => state.isActive;

  /// Check if the session can be cancelled
  bool get canCancel => state.isActive;

  /// Handle app lifecycle changes
  void _handleAppLifecycleChange(AppLifecycleState? previous, AppLifecycleState current) {
    if (current == AppLifecycleState.paused && state.isActive) {
      // App is going to background with active recording
      Logger.info('App backgrounded with active recording session');
      _saveSessionState();
    } else if (current == AppLifecycleState.resumed && previous == AppLifecycleState.paused) {
      // App resumed from background
      Logger.info('App resumed from background');
      _restoreSessionState();
    }
  }

  /// Save current session state for persistence
  void _saveSessionState() {
    if (state.config == null || !state.isActive) return;

    try {
      final sessionState = SessionState(
        sessionId: state.sessionId,
        mode: state.config!.mode.value,
        duration: state.config!.duration.inSeconds,
        difficulty: state.config!.difficulty.value,
        topic: state.config!.topic,
        startTime: state.startTime,
        isPaused: state.status == RecordingSessionStatus.paused,
      );

      ref.read(sessionStatePersistenceProvider.notifier).saveState(sessionState);
      Logger.info('Recording session state saved for background');
    } catch (e) {
      Logger.error('Failed to save recording session state', error: e);
    }
  }

  /// Restore session state after app resume
  void _restoreSessionState() {
    ref.read(sessionStatePersistenceProvider.future).then((savedState) {
      if (savedState?.hasActiveSession == true) {
        Logger.info('Restoring recording session state after app resume');
        
        try {
          final config = RecordingSessionConfig(
            mode: PracticeMode.fromString(savedState!.mode!),
            difficulty: DifficultyLevel.fromString(savedState.difficulty!),
            duration: Duration(seconds: savedState.duration!),
            topic: savedState.topic,
          );

          state = state.copyWith(
            sessionId: savedState.sessionId,
            config: config,
            status: savedState.isPaused 
                ? RecordingSessionStatus.paused 
                : RecordingSessionStatus.recording,
            startTime: savedState.startTime,
          );

          Logger.info('Recording session state restored successfully');
        } catch (e) {
          Logger.error('Failed to restore recording session state', error: e);
          // Clear invalid saved state
          ref.read(sessionStatePersistenceProvider.notifier).clearState();
        }
      }
    }).catchError((e) {
      Logger.error('Failed to load saved session state', error: e);
    });
  }

  /// Clear saved session state
  void _clearSavedSessionState() {
    ref.read(sessionStatePersistenceProvider.notifier).clearState();
  }
}