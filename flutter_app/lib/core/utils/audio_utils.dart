import 'dart:convert';
import 'dart:typed_data';
import '../errors/exceptions.dart';
import 'logger.dart';

/// Audio processing utilities for the Oratore app
class AudioUtils {
  /// Convert audio bytes to base64 string for API transmission
  static String encodeAudioToBase64(Uint8List audioBytes) {
    try {
      Logger.audio('Encoding audio to base64', event: 'ENCODE');
      final base64String = base64.encode(audioBytes);
      Logger.audio('Audio encoded successfully, size: ${audioBytes.length} bytes');
      return base64String;
    } catch (e) {
      Logger.error('Failed to encode audio to base64', error: e);
      throw const AudioRecordingException(
        'Failed to encode audio data',
        AudioRecordingErrorType.processingFailed,
      );
    }
  }

  /// Decode base64 string back to audio bytes
  static Uint8List decodeBase64ToAudio(String base64String) {
    try {
      Logger.audio('Decoding base64 to audio', event: 'DECODE');
      final audioBytes = base64.decode(base64String);
      Logger.audio('Audio decoded successfully, size: ${audioBytes.length} bytes');
      return audioBytes;
    } catch (e) {
      Logger.error('Failed to decode base64 to audio', error: e);
      throw const AudioRecordingException(
        'Failed to decode audio data',
        AudioRecordingErrorType.processingFailed,
      );
    }
  }

  /// Validate audio data format and size
  static bool isValidAudioData(Uint8List audioBytes) {
    // Check minimum size (should be at least 1KB for a valid recording)
    if (audioBytes.length < 1024) {
      Logger.warning('Audio data too small: ${audioBytes.length} bytes');
      return false;
    }

    // Check maximum size (limit to 50MB to prevent memory issues)
    if (audioBytes.length > 50 * 1024 * 1024) {
      Logger.warning('Audio data too large: ${audioBytes.length} bytes');
      return false;
    }

    return true;
  }

  /// Calculate estimated recording duration based on file size
  /// This is a rough estimate based on typical audio compression
  static Duration estimateDuration(int audioBytes, {int sampleRate = 44100, int bitRate = 128000}) {
    try {
      // Rough calculation: bytes * 8 bits/byte / bitRate = seconds
      final estimatedSeconds = (audioBytes * 8) / bitRate;
      return Duration(milliseconds: (estimatedSeconds * 1000).round());
    } catch (e) {
      Logger.warning('Failed to estimate audio duration', error: e);
      return Duration.zero;
    }
  }

  /// Format audio file size for display
  static String formatAudioSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Check if audio format is supported
  static bool isSupportedFormat(String format) {
    const supportedFormats = ['aac', 'mp3', 'wav', 'webm', 'm4a'];
    return supportedFormats.contains(format.toLowerCase());
  }

  /// Get recommended audio settings for recording
  static Map<String, dynamic> getRecommendedSettings() {
    return {
      'sampleRate': 44100,
      'bitRate': 128000,
      'format': 'aac',
      'channels': 1, // Mono for speech
      'quality': 'high',
    };
  }

  /// Validate recording duration
  static bool isValidRecordingDuration(Duration duration, Duration expectedDuration) {
    // Allow 10% tolerance for recording duration
    final tolerance = expectedDuration * 0.1;
    final minDuration = expectedDuration - tolerance;
    final maxDuration = expectedDuration + tolerance;
    
    return duration >= minDuration && duration <= maxDuration;
  }
}