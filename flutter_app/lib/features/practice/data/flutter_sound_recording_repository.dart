import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/errors/exceptions.dart';
import '../../../core/utils/audio_utils.dart';
import '../../../core/utils/logger.dart';
import 'audio_recording_repository.dart';

/// Flutter Sound implementation of AudioRecordingRepository
class FlutterSoundRecordingRepository implements AudioRecordingRepository {
  FlutterSoundRecorder? _recorder;
  StreamController<RecordingState>? _stateController;
  Timer? _durationTimer;
  String? _currentRecordingPath;
  DateTime? _recordingStartTime;
  Duration _currentDuration = Duration.zero;
  RecordingStatus _currentStatus = RecordingStatus.idle;
  final AudioConfig _config;

  FlutterSoundRecordingRepository({
    AudioConfig? config,
  }) : _config = config ?? const AudioConfig();

  @override
  Stream<RecordingState> get recordingStream {
    _stateController ??= StreamController<RecordingState>.broadcast();
    return _stateController!.stream;
  }

  @override
  bool get isRecording => _currentStatus == RecordingStatus.recording;

  @override
  bool get isPaused => _currentStatus == RecordingStatus.paused;

  @override
  Duration get currentDuration => _currentDuration;

  /// Initialize the recorder if not already initialized
  Future<void> _initializeRecorder() async {
    if (_recorder != null) return;

    try {
      Logger.audio('Initializing Flutter Sound recorder');
      _recorder = FlutterSoundRecorder();
      await _recorder!.openRecorder();
      Logger.audio('Flutter Sound recorder initialized successfully');
    } catch (e) {
      Logger.error('Failed to initialize recorder', error: e);
      throw AudioRecordingException(
        'Failed to initialize audio recorder: ${e.toString()}',
        AudioRecordingErrorType.deviceNotAvailable,
        originalError: e,
      );
    }
  }

  /// Get the codec for the specified audio format
  Codec _getCodec(AudioFormat format) {
    switch (format) {
      case AudioFormat.aac:
        return Codec.aacADTS;
      case AudioFormat.mp3:
        return Codec.mp3;
      case AudioFormat.wav:
        return Codec.pcm16WAV;
      case AudioFormat.webm:
        return Codec.opusWebM;
      case AudioFormat.m4a:
        return Codec.aacMP4;
    }
  }

  /// Get file extension for the audio format
  String _getFileExtension(AudioFormat format) {
    switch (format) {
      case AudioFormat.aac:
        return 'aac';
      case AudioFormat.mp3:
        return 'mp3';
      case AudioFormat.wav:
        return 'wav';
      case AudioFormat.webm:
        return 'webm';
      case AudioFormat.m4a:
        return 'm4a';
    }
  }

  /// Generate a unique file path for recording
  Future<String> _generateRecordingPath() async {
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = _getFileExtension(_config.format);
    return '${directory.path}/recording_$timestamp.$extension';
  }

  /// Update recording state and notify listeners
  void _updateState(RecordingStatus status, {String? errorMessage, double? amplitude}) {
    _currentStatus = status;
    final state = RecordingState(
      status: status,
      duration: _currentDuration,
      amplitude: amplitude,
      errorMessage: errorMessage,
      timestamp: DateTime.now(),
    );

    Logger.audio('Recording state updated: $status, duration: $_currentDuration');
    _stateController?.add(state);
  }

  /// Start the duration timer
  void _startDurationTimer() {
    _recordingStartTime = DateTime.now();
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_recordingStartTime != null && isRecording) {
        _currentDuration = DateTime.now().difference(_recordingStartTime!);
        _updateState(_currentStatus);
      }
    });
  }

  /// Stop the duration timer
  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
    _recordingStartTime = null;
  }

  @override
  Future<bool> hasPermission() async {
    try {
      final status = await Permission.microphone.status;
      final hasPermission = status == PermissionStatus.granted;
      Logger.audio('Microphone permission status: $status');
      return hasPermission;
    } catch (e) {
      Logger.error('Failed to check microphone permission', error: e);
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      Logger.audio('Requesting microphone permission');
      final status = await Permission.microphone.request();
      final granted = status == PermissionStatus.granted;
      Logger.audio('Microphone permission ${granted ? 'granted' : 'denied'}');
      return granted;
    } catch (e) {
      Logger.error('Failed to request microphone permission', error: e);
      throw PermissionException(
        'Failed to request microphone permission: ${e.toString()}',
        PermissionType.microphone,
        originalError: e,
      );
    }
  }

  @override
  Future<void> startRecording() async {
    try {
      Logger.audio('Starting audio recording');
      _updateState(RecordingStatus.initializing);

      // Check permission first
      if (!await hasPermission()) {
        final granted = await requestPermission();
        if (!granted) {
          throw const PermissionException(
            'Microphone permission is required for recording',
            PermissionType.microphone,
          );
        }
      }

      // Initialize recorder
      await _initializeRecorder();

      // Generate recording path
      _currentRecordingPath = await _generateRecordingPath();

      // Configure recording settings
      final codec = _getCodec(_config.format);
      
      // Start recording
      await _recorder!.startRecorder(
        toFile: _currentRecordingPath,
        codec: codec,
        sampleRate: _config.sampleRate,
        bitRate: _config.bitRate,
        numChannels: _config.channels,
      );

      // Start tracking duration
      _currentDuration = Duration.zero;
      _startDurationTimer();
      _updateState(RecordingStatus.recording);

      Logger.audio('Recording started successfully at: $_currentRecordingPath');
    } catch (e) {
      Logger.error('Failed to start recording', error: e);
      _updateState(RecordingStatus.error, errorMessage: e.toString());
      
      if (e is PermissionException) {
        rethrow;
      } else {
        throw AudioRecordingException(
          'Failed to start recording: ${e.toString()}',
          AudioRecordingErrorType.recordingFailed,
          originalError: e,
        );
      }
    }
  }

  @override
  Future<String> stopRecording() async {
    try {
      Logger.audio('Stopping audio recording');
      _updateState(RecordingStatus.stopping);

      if (_recorder == null || !isRecording) {
        throw const AudioRecordingException(
          'No active recording to stop',
          AudioRecordingErrorType.recordingFailed,
        );
      }

      // Stop the recorder
      await _recorder!.stopRecorder();
      _stopDurationTimer();

      _updateState(RecordingStatus.processing);

      // Read the recorded file
      if (_currentRecordingPath == null || !File(_currentRecordingPath!).existsSync()) {
        throw const AudioRecordingException(
          'Recording file not found',
          AudioRecordingErrorType.processingFailed,
        );
      }

      final audioFile = File(_currentRecordingPath!);
      final audioBytes = await audioFile.readAsBytes();

      // Validate audio data
      if (!AudioUtils.isValidAudioData(audioBytes)) {
        throw const AudioRecordingException(
          'Invalid audio data recorded',
          AudioRecordingErrorType.processingFailed,
        );
      }

      // Convert to base64
      final base64Audio = AudioUtils.encodeAudioToBase64(audioBytes);

      // Clean up the temporary file
      try {
        await audioFile.delete();
      } catch (e) {
        Logger.warning('Failed to delete temporary recording file', error: e);
      }

      _updateState(RecordingStatus.completed);
      Logger.audio('Recording completed successfully, size: ${AudioUtils.formatAudioSize(audioBytes.length)}');

      return base64Audio;
    } catch (e) {
      Logger.error('Failed to stop recording', error: e);
      _updateState(RecordingStatus.error, errorMessage: e.toString());
      
      if (e is AudioRecordingException) {
        rethrow;
      } else {
        throw AudioRecordingException(
          'Failed to stop recording: ${e.toString()}',
          AudioRecordingErrorType.processingFailed,
          originalError: e,
        );
      }
    }
  }

  @override
  Future<void> pauseRecording() async {
    try {
      Logger.audio('Pausing audio recording');
      
      if (_recorder == null || !isRecording) {
        throw const AudioRecordingException(
          'No active recording to pause',
          AudioRecordingErrorType.recordingFailed,
        );
      }

      await _recorder!.pauseRecorder();
      _stopDurationTimer();
      _updateState(RecordingStatus.paused);

      Logger.audio('Recording paused successfully');
    } catch (e) {
      Logger.error('Failed to pause recording', error: e);
      _updateState(RecordingStatus.error, errorMessage: e.toString());
      throw AudioRecordingException(
        'Failed to pause recording: ${e.toString()}',
        AudioRecordingErrorType.recordingFailed,
        originalError: e,
      );
    }
  }

  @override
  Future<void> resumeRecording() async {
    try {
      Logger.audio('Resuming audio recording');
      
      if (_recorder == null || !isPaused) {
        throw const AudioRecordingException(
          'No paused recording to resume',
          AudioRecordingErrorType.recordingFailed,
        );
      }

      await _recorder!.resumeRecorder();
      _startDurationTimer();
      _updateState(RecordingStatus.recording);

      Logger.audio('Recording resumed successfully');
    } catch (e) {
      Logger.error('Failed to resume recording', error: e);
      _updateState(RecordingStatus.error, errorMessage: e.toString());
      throw AudioRecordingException(
        'Failed to resume recording: ${e.toString()}',
        AudioRecordingErrorType.recordingFailed,
        originalError: e,
      );
    }
  }

  @override
  Future<void> cancelRecording() async {
    try {
      Logger.audio('Cancelling audio recording');
      
      if (_recorder != null && (isRecording || isPaused)) {
        await _recorder!.stopRecorder();
      }

      _stopDurationTimer();
      _currentDuration = Duration.zero;

      // Clean up the temporary file if it exists
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (file.existsSync()) {
          try {
            await file.delete();
          } catch (e) {
            Logger.warning('Failed to delete cancelled recording file', error: e);
          }
        }
        _currentRecordingPath = null;
      }

      _updateState(RecordingStatus.idle);
      Logger.audio('Recording cancelled successfully');
    } catch (e) {
      Logger.error('Failed to cancel recording', error: e);
      _updateState(RecordingStatus.error, errorMessage: e.toString());
      throw AudioRecordingException(
        'Failed to cancel recording: ${e.toString()}',
        AudioRecordingErrorType.recordingFailed,
        originalError: e,
      );
    }
  }

  @override
  Future<void> dispose() async {
    try {
      Logger.audio('Disposing audio recording repository');
      
      // Cancel any active recording
      if (isRecording || isPaused) {
        await cancelRecording();
      }

      // Stop timer
      _stopDurationTimer();

      // Close recorder
      if (_recorder != null) {
        await _recorder!.closeRecorder();
        _recorder = null;
      }

      // Close stream controller
      await _stateController?.close();
      _stateController = null;

      Logger.audio('Audio recording repository disposed successfully');
    } catch (e) {
      Logger.error('Failed to dispose audio recording repository', error: e);
    }
  }
}