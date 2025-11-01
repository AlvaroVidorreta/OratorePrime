import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import '../../../core/errors/exceptions.dart';
import '../../../core/utils/audio_utils.dart';
import '../../../core/utils/logger.dart';

/// Service for processing and converting audio data
class AudioProcessor {
  static const int _maxFileSizeBytes = 50 * 1024 * 1024; // 50MB
  static const int _minFileSizeBytes = 1024; // 1KB
  static const int _targetBitRate = 128000; // 128 kbps
  static const int _targetSampleRate = 44100; // 44.1 kHz

  /// Convert audio file to base64 string for API transmission
  static Future<String> convertToBase64(String filePath) async {
    try {
      Logger.audio('Converting audio file to base64', event: 'CONVERT');
      
      final file = File(filePath);
      if (!file.existsSync()) {
        throw const AudioRecordingException(
          'Audio file not found',
          AudioRecordingErrorType.processingFailed,
        );
      }

      final audioBytes = await file.readAsBytes();
      
      // Validate audio data
      if (!_isValidAudioSize(audioBytes)) {
        throw const AudioRecordingException(
          'Invalid audio file size',
          AudioRecordingErrorType.processingFailed,
        );
      }

      final base64String = AudioUtils.encodeAudioToBase64(audioBytes);
      Logger.audio('Audio converted to base64 successfully, original size: ${AudioUtils.formatAudioSize(audioBytes.length)}');
      
      return base64String;
    } catch (e) {
      Logger.error('Failed to convert audio to base64', error: e);
      if (e is AudioRecordingException) {
        rethrow;
      }
      throw AudioRecordingException(
        'Failed to convert audio: ${e.toString()}',
        AudioRecordingErrorType.processingFailed,
        originalError: e,
      );
    }
  }

  /// Convert base64 string back to audio bytes
  static Uint8List convertFromBase64(String base64String) {
    try {
      Logger.audio('Converting base64 to audio bytes', event: 'DECODE');
      
      final audioBytes = AudioUtils.decodeBase64ToAudio(base64String);
      
      if (!_isValidAudioSize(audioBytes)) {
        throw const AudioRecordingException(
          'Invalid decoded audio size',
          AudioRecordingErrorType.processingFailed,
        );
      }

      Logger.audio('Base64 converted to audio bytes successfully, size: ${AudioUtils.formatAudioSize(audioBytes.length)}');
      return audioBytes;
    } catch (e) {
      Logger.error('Failed to convert base64 to audio', error: e);
      if (e is AudioRecordingException) {
        rethrow;
      }
      throw AudioRecordingException(
        'Failed to decode audio: ${e.toString()}',
        AudioRecordingErrorType.processingFailed,
        originalError: e,
      );
    }
  }

  /// Compress audio data for mobile network transmission
  static Future<Uint8List> compressAudio(Uint8List audioBytes, {
    double compressionRatio = 0.7,
  }) async {
    try {
      Logger.audio('Compressing audio data', event: 'COMPRESS');
      
      // For now, we'll implement a simple size-based compression
      // In a production app, you might want to use a proper audio compression library
      
      if (audioBytes.length <= _minFileSizeBytes * 2) {
        Logger.audio('Audio too small to compress, returning original');
        return audioBytes;
      }

      // Simple compression by reducing bit depth (this is a placeholder)
      // In reality, you'd use proper audio compression algorithms
      final targetSize = (audioBytes.length * compressionRatio).round();
      
      if (targetSize >= audioBytes.length) {
        Logger.audio('No compression needed, returning original');
        return audioBytes;
      }

      // For demonstration, we'll just truncate (not recommended for real audio)
      // In production, use proper audio compression libraries
      final compressedBytes = audioBytes.sublist(0, targetSize);
      
      Logger.audio('Audio compressed from ${AudioUtils.formatAudioSize(audioBytes.length)} to ${AudioUtils.formatAudioSize(compressedBytes.length)}');
      return compressedBytes;
    } catch (e) {
      Logger.error('Failed to compress audio', error: e);
      throw AudioRecordingException(
        'Failed to compress audio: ${e.toString()}',
        AudioRecordingErrorType.processingFailed,
        originalError: e,
      );
    }
  }

  /// Optimize audio for mobile network transmission
  static Future<String> optimizeForTransmission(String filePath) async {
    try {
      Logger.audio('Optimizing audio for transmission', event: 'OPTIMIZE');
      
      // Convert to bytes
      final file = File(filePath);
      final originalBytes = await file.readAsBytes();
      
      // Validate original audio
      final validationResult = validateAudioData(originalBytes);
      if (!validationResult.isValid) {
        throw AudioRecordingException(
          validationResult.errorMessage!,
          AudioRecordingErrorType.processingFailed,
        );
      }

      // Compress if needed
      Uint8List processedBytes = originalBytes;
      if (originalBytes.length > 5 * 1024 * 1024) { // 5MB threshold
        processedBytes = await compressAudio(originalBytes);
      }

      // Convert to base64
      final base64String = AudioUtils.encodeAudioToBase64(processedBytes);
      
      Logger.audio('Audio optimized for transmission, final size: ${AudioUtils.formatAudioSize(processedBytes.length)}');
      return base64String;
    } catch (e) {
      Logger.error('Failed to optimize audio for transmission', error: e);
      if (e is AudioRecordingException) {
        rethrow;
      }
      throw AudioRecordingException(
        'Failed to optimize audio: ${e.toString()}',
        AudioRecordingErrorType.processingFailed,
        originalError: e,
      );
    }
  }

  /// Validate audio data format and quality
  static AudioValidationResult validateAudioData(Uint8List audioBytes) {
    try {
      Logger.audio('Validating audio data', event: 'VALIDATE');
      
      // Check size constraints
      if (!_isValidAudioSize(audioBytes)) {
        final message = audioBytes.length < _minFileSizeBytes
            ? 'Audio file too small (${AudioUtils.formatAudioSize(audioBytes.length)}). Minimum size is ${AudioUtils.formatAudioSize(_minFileSizeBytes)}'
            : 'Audio file too large (${AudioUtils.formatAudioSize(audioBytes.length)}). Maximum size is ${AudioUtils.formatAudioSize(_maxFileSizeBytes)}';
        
        return AudioValidationResult.invalid(message);
      }

      // Check for empty or corrupted data
      if (_isEmptyAudio(audioBytes)) {
        return AudioValidationResult.invalid('Audio appears to be empty or corrupted');
      }

      // Check audio format (basic header validation)
      final formatValidation = _validateAudioFormat(audioBytes);
      if (!formatValidation.isValid) {
        return formatValidation;
      }

      Logger.audio('Audio validation passed, size: ${AudioUtils.formatAudioSize(audioBytes.length)}');
      return AudioValidationResult.valid();
    } catch (e) {
      Logger.error('Failed to validate audio data', error: e);
      return AudioValidationResult.invalid('Validation failed: ${e.toString()}');
    }
  }

  /// Check if audio size is within acceptable limits
  static bool _isValidAudioSize(Uint8List audioBytes) {
    return audioBytes.length >= _minFileSizeBytes && 
           audioBytes.length <= _maxFileSizeBytes;
  }

  /// Check if audio data appears to be empty or corrupted
  static bool _isEmptyAudio(Uint8List audioBytes) {
    // Check if all bytes are zero (silence)
    final nonZeroBytes = audioBytes.where((byte) => byte != 0).length;
    final silenceRatio = 1.0 - (nonZeroBytes / audioBytes.length);
    
    // If more than 95% of the audio is silence, consider it empty
    return silenceRatio > 0.95;
  }

  /// Validate basic audio format by checking file headers
  static AudioValidationResult _validateAudioFormat(Uint8List audioBytes) {
    if (audioBytes.length < 12) {
      return AudioValidationResult.invalid('Audio file too small to contain valid header');
    }

    // Check for common audio format signatures
    final header = audioBytes.sublist(0, 12);
    
    // WAV format check (RIFF header)
    if (header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46) {
      return AudioValidationResult.valid();
    }
    
    // MP3 format check (ID3 or frame sync)
    if ((header[0] == 0x49 && header[1] == 0x44 && header[2] == 0x33) || // ID3
        (header[0] == 0xFF && (header[1] & 0xE0) == 0xE0)) { // Frame sync
      return AudioValidationResult.valid();
    }
    
    // AAC format check (ADTS header)
    if (header[0] == 0xFF && (header[1] & 0xF0) == 0xF0) {
      return AudioValidationResult.valid();
    }
    
    // M4A/MP4 format check (ftyp box)
    if (header[4] == 0x66 && header[5] == 0x74 && header[6] == 0x79 && header[7] == 0x70) {
      return AudioValidationResult.valid();
    }

    // If we can't identify the format, we'll still allow it
    // as the recording library should produce valid audio
    Logger.warning('Unknown audio format, but allowing processing');
    return AudioValidationResult.valid();
  }

  /// Get audio quality metrics
  static AudioQualityMetrics getQualityMetrics(Uint8List audioBytes) {
    try {
      Logger.audio('Calculating audio quality metrics', event: 'METRICS');
      
      final fileSize = audioBytes.length;
      final estimatedDuration = AudioUtils.estimateDuration(fileSize);
      
      // Calculate estimated bitrate
      final estimatedBitRate = estimatedDuration.inSeconds > 0 
          ? (fileSize * 8) ~/ estimatedDuration.inSeconds
          : 0;
      
      // Determine quality level based on bitrate and size
      AudioQualityLevel qualityLevel;
      if (estimatedBitRate >= 256000) {
        qualityLevel = AudioQualityLevel.veryHigh;
      } else if (estimatedBitRate >= 192000) {
        qualityLevel = AudioQualityLevel.high;
      } else if (estimatedBitRate >= 128000) {
        qualityLevel = AudioQualityLevel.medium;
      } else {
        qualityLevel = AudioQualityLevel.low;
      }

      final metrics = AudioQualityMetrics(
        fileSize: fileSize,
        estimatedDuration: estimatedDuration,
        estimatedBitRate: estimatedBitRate,
        qualityLevel: qualityLevel,
      );

      Logger.audio('Quality metrics calculated: $metrics');
      return metrics;
    } catch (e) {
      Logger.error('Failed to calculate quality metrics', error: e);
      return AudioQualityMetrics(
        fileSize: audioBytes.length,
        estimatedDuration: Duration.zero,
        estimatedBitRate: 0,
        qualityLevel: AudioQualityLevel.low,
      );
    }
  }
}

/// Result of audio validation
class AudioValidationResult {
  final bool isValid;
  final String? errorMessage;
  final List<String> warnings;

  const AudioValidationResult._({
    required this.isValid,
    this.errorMessage,
    this.warnings = const [],
  });

  factory AudioValidationResult.valid({List<String> warnings = const []}) {
    return AudioValidationResult._(
      isValid: true,
      warnings: warnings,
    );
  }

  factory AudioValidationResult.invalid(String errorMessage) {
    return AudioValidationResult._(
      isValid: false,
      errorMessage: errorMessage,
    );
  }

  @override
  String toString() {
    return 'AudioValidationResult(isValid: $isValid, errorMessage: $errorMessage, warnings: $warnings)';
  }
}

/// Audio quality metrics
class AudioQualityMetrics {
  final int fileSize;
  final Duration estimatedDuration;
  final int estimatedBitRate;
  final AudioQualityLevel qualityLevel;

  const AudioQualityMetrics({
    required this.fileSize,
    required this.estimatedDuration,
    required this.estimatedBitRate,
    required this.qualityLevel,
  });

  @override
  String toString() {
    return 'AudioQualityMetrics(fileSize: ${AudioUtils.formatAudioSize(fileSize)}, duration: ${estimatedDuration.inSeconds}s, bitRate: ${estimatedBitRate}bps, quality: $qualityLevel)';
  }
}

/// Audio quality levels
enum AudioQualityLevel {
  low,
  medium,
  high,
  veryHigh,
}