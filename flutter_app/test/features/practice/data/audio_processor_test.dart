import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/features/practice/data/audio_processor.dart';
import 'package:oratore/core/errors/exceptions.dart';

void main() {
  group('AudioProcessor', () {
    group('convertFromBase64', () {
      test('should convert valid base64 to audio bytes', () {
        // Arrange - Create a simple valid base64 string
        final testData = Uint8List.fromList(List.generate(2048, (index) => index % 256));
        final validBase64 = base64Encode(testData);
        
        // Act
        final result = AudioProcessor.convertFromBase64(validBase64);
        
        // Assert
        expect(result, isA<Uint8List>());
        expect(result.length, greaterThan(0));
        expect(result.length, equals(testData.length));
      });

      test('should throw AudioRecordingException for invalid base64', () {
        // Arrange
        const invalidBase64 = 'invalid-base64-string!@#';
        
        // Act & Assert
        expect(
          () => AudioProcessor.convertFromBase64(invalidBase64),
          throwsA(isA<AudioRecordingException>()),
        );
      });

      test('should throw AudioRecordingException for empty base64', () {
        // Arrange
        const emptyBase64 = '';
        
        // Act & Assert
        expect(
          () => AudioProcessor.convertFromBase64(emptyBase64),
          throwsA(isA<AudioRecordingException>()),
        );
      });
    });

    group('compressAudio', () {
      test('should compress large audio data', () async {
        // Arrange
        final largeAudioData = Uint8List.fromList(
          List.generate(10000, (index) => index % 256),
        );
        
        // Act
        final compressed = await AudioProcessor.compressAudio(
          largeAudioData,
          compressionRatio: 0.5,
        );
        
        // Assert
        expect(compressed.length, lessThan(largeAudioData.length));
      });

      test('should return original data for small audio', () async {
        // Arrange
        final smallAudioData = Uint8List.fromList([1, 2, 3, 4, 5]);
        
        // Act
        final result = await AudioProcessor.compressAudio(smallAudioData);
        
        // Assert
        expect(result, equals(smallAudioData));
      });

      test('should handle compression ratio correctly', () async {
        // Arrange
        final audioData = Uint8List.fromList(
          List.generate(5000, (index) => index % 256),
        );
        
        // Act
        final compressed50 = await AudioProcessor.compressAudio(
          audioData,
          compressionRatio: 0.5,
        );
        final compressed70 = await AudioProcessor.compressAudio(
          audioData,
          compressionRatio: 0.7,
        );
        
        // Assert
        expect(compressed50.length, lessThan(compressed70.length));
        expect(compressed70.length, lessThan(audioData.length));
      });
    });

    group('validateAudioData', () {
      test('should validate correct audio size', () {
        // Arrange
        final validAudioData = Uint8List.fromList(
          List.generate(2048, (index) => index % 256), // 2KB
        );
        
        // Act
        final result = AudioProcessor.validateAudioData(validAudioData);
        
        // Assert
        expect(result.isValid, isTrue);
        expect(result.errorMessage, isNull);
      });

      test('should reject audio that is too small', () {
        // Arrange
        final tooSmallAudio = Uint8List.fromList([1, 2, 3]); // 3 bytes
        
        // Act
        final result = AudioProcessor.validateAudioData(tooSmallAudio);
        
        // Assert
        expect(result.isValid, isFalse);
        expect(result.errorMessage, contains('too small'));
      });

      test('should reject audio that is too large', () {
        // Arrange
        final tooLargeAudio = Uint8List.fromList(
          List.generate(60 * 1024 * 1024, (index) => index % 256), // 60MB
        );
        
        // Act
        final result = AudioProcessor.validateAudioData(tooLargeAudio);
        
        // Assert
        expect(result.isValid, isFalse);
        expect(result.errorMessage, contains('too large'));
      });

      test('should reject empty/silent audio', () {
        // Arrange
        final silentAudio = Uint8List.fromList(
          List.generate(2048, (index) => 0), // All zeros
        );
        
        // Act
        final result = AudioProcessor.validateAudioData(silentAudio);
        
        // Assert
        expect(result.isValid, isFalse);
        expect(result.errorMessage, contains('empty or corrupted'));
      });

      test('should accept audio with valid content', () {
        // Arrange
        final validAudio = Uint8List.fromList([
          // WAV header
          0x52, 0x49, 0x46, 0x46, // "RIFF"
          0x24, 0x08, 0x00, 0x00, // File size
          0x57, 0x41, 0x56, 0x45, // "WAVE"
          ...List.generate(2000, (index) => (index * 17) % 256), // Audio data
        ]);
        
        // Act
        final result = AudioProcessor.validateAudioData(validAudio);
        
        // Assert
        expect(result.isValid, isTrue);
      });
    });

    group('getQualityMetrics', () {
      test('should calculate quality metrics for audio data', () {
        // Arrange
        final audioData = Uint8List.fromList(
          List.generate(44100 * 2, (index) => index % 256), // ~1 second of audio
        );
        
        // Act
        final metrics = AudioProcessor.getQualityMetrics(audioData);
        
        // Assert
        expect(metrics.fileSize, equals(audioData.length));
        expect(metrics.estimatedDuration.inSeconds, greaterThan(0));
        expect(metrics.estimatedBitRate, greaterThan(0));
        expect(metrics.qualityLevel, isA<AudioQualityLevel>());
      });

      test('should determine quality level based on bitrate', () {
        // Arrange
        final highQualityAudio = Uint8List.fromList(
          List.generate(1000000, (index) => index % 256), // Large file for high bitrate
        );
        final lowQualityAudio = Uint8List.fromList(
          List.generate(10000, (index) => index % 256), // Small file for low bitrate
        );
        
        // Act
        final highMetrics = AudioProcessor.getQualityMetrics(highQualityAudio);
        final lowMetrics = AudioProcessor.getQualityMetrics(lowQualityAudio);
        
        // Assert
        expect(highMetrics.estimatedBitRate, greaterThan(lowMetrics.estimatedBitRate));
      });
    });
  });

  group('AudioValidationResult', () {
    test('should create valid result', () {
      // Act
      final result = AudioValidationResult.valid();
      
      // Assert
      expect(result.isValid, isTrue);
      expect(result.errorMessage, isNull);
      expect(result.warnings, isEmpty);
    });

    test('should create invalid result with message', () {
      // Arrange
      const errorMessage = 'Test error message';
      
      // Act
      final result = AudioValidationResult.invalid(errorMessage);
      
      // Assert
      expect(result.isValid, isFalse);
      expect(result.errorMessage, equals(errorMessage));
    });

    test('should create valid result with warnings', () {
      // Arrange
      const warnings = ['Warning 1', 'Warning 2'];
      
      // Act
      final result = AudioValidationResult.valid(warnings: warnings);
      
      // Assert
      expect(result.isValid, isTrue);
      expect(result.warnings, equals(warnings));
    });
  });

  group('AudioQualityMetrics', () {
    test('should create metrics with all properties', () {
      // Arrange
      const fileSize = 1024;
      const duration = Duration(seconds: 5);
      const bitRate = 128000;
      const quality = AudioQualityLevel.high;
      
      // Act
      final metrics = AudioQualityMetrics(
        fileSize: fileSize,
        estimatedDuration: duration,
        estimatedBitRate: bitRate,
        qualityLevel: quality,
      );
      
      // Assert
      expect(metrics.fileSize, equals(fileSize));
      expect(metrics.estimatedDuration, equals(duration));
      expect(metrics.estimatedBitRate, equals(bitRate));
      expect(metrics.qualityLevel, equals(quality));
    });

    test('should have meaningful toString representation', () {
      // Arrange
      const metrics = AudioQualityMetrics(
        fileSize: 1024,
        estimatedDuration: Duration(seconds: 5),
        estimatedBitRate: 128000,
        qualityLevel: AudioQualityLevel.high,
      );
      
      // Act
      final stringRepresentation = metrics.toString();
      
      // Assert
      expect(stringRepresentation, contains('1.0 KB'));
      expect(stringRepresentation, contains('5s'));
      expect(stringRepresentation, contains('128000bps'));
      expect(stringRepresentation, contains('high'));
    });
  });
}