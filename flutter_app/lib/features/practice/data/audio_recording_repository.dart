import 'dart:async';
import 'dart:typed_data';

/// Abstract repository interface for audio recording functionality
abstract class AudioRecordingRepository {
  /// Start recording audio
  Future<void> startRecording();
  
  /// Stop recording and return the recorded audio as base64 string
  Future<String> stopRecording();
  
  /// Pause the current recording
  Future<void> pauseRecording();
  
  /// Resume a paused recording
  Future<void> resumeRecording();
  
  /// Cancel the current recording without saving
  Future<void> cancelRecording();
  
  /// Stream of recording state changes
  Stream<RecordingState> get recordingStream;
  
  /// Check if microphone permission is granted
  Future<bool> hasPermission();
  
  /// Request microphone permission
  Future<bool> requestPermission();
  
  /// Check if recording is currently active
  bool get isRecording;
  
  /// Check if recording is currently paused
  bool get isPaused;
  
  /// Get current recording duration
  Duration get currentDuration;
  
  /// Dispose resources
  Future<void> dispose();
}

/// Recording state data class
class RecordingState {
  final RecordingStatus status;
  final Duration duration;
  final double? amplitude;
  final String? errorMessage;
  final DateTime timestamp;

  const RecordingState({
    required this.status,
    required this.duration,
    this.amplitude,
    this.errorMessage,
    required this.timestamp,
  });

  RecordingState copyWith({
    RecordingStatus? status,
    Duration? duration,
    double? amplitude,
    String? errorMessage,
    DateTime? timestamp,
  }) {
    return RecordingState(
      status: status ?? this.status,
      duration: duration ?? this.duration,
      amplitude: amplitude ?? this.amplitude,
      errorMessage: errorMessage ?? this.errorMessage,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecordingState &&
        other.status == status &&
        other.duration == duration &&
        other.amplitude == amplitude &&
        other.errorMessage == errorMessage &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return status.hashCode ^
        duration.hashCode ^
        amplitude.hashCode ^
        errorMessage.hashCode ^
        timestamp.hashCode;
  }

  @override
  String toString() {
    return 'RecordingState(status: $status, duration: $duration, amplitude: $amplitude, errorMessage: $errorMessage, timestamp: $timestamp)';
  }
}

/// Recording status enumeration
enum RecordingStatus {
  idle,
  initializing,
  recording,
  paused,
  stopping,
  processing,
  completed,
  error,
}

/// Audio format configuration
class AudioConfig {
  final int sampleRate;
  final int bitRate;
  final AudioFormat format;
  final int channels;
  final AudioQuality quality;

  const AudioConfig({
    this.sampleRate = 44100,
    this.bitRate = 128000,
    this.format = AudioFormat.aac,
    this.channels = 1,
    this.quality = AudioQuality.high,
  });

  Map<String, dynamic> toMap() {
    return {
      'sampleRate': sampleRate,
      'bitRate': bitRate,
      'format': format.name,
      'channels': channels,
      'quality': quality.name,
    };
  }

  @override
  String toString() {
    return 'AudioConfig(sampleRate: $sampleRate, bitRate: $bitRate, format: $format, channels: $channels, quality: $quality)';
  }
}

/// Supported audio formats
enum AudioFormat {
  aac,
  mp3,
  wav,
  webm,
  m4a,
}

/// Audio quality levels
enum AudioQuality {
  low,
  medium,
  high,
  veryHigh,
}