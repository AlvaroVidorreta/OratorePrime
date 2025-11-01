import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    group('formatDuration', () {
      test('should format minutes correctly', () {
        expect(Formatters.formatDuration(5), '5m');
        expect(Formatters.formatDuration(30), '30m');
        expect(Formatters.formatDuration(59), '59m');
      });

      test('should format hours correctly', () {
        expect(Formatters.formatDuration(60), '1h');
        expect(Formatters.formatDuration(120), '2h');
      });

      test('should format hours and minutes correctly', () {
        expect(Formatters.formatDuration(65), '1h 5m');
        expect(Formatters.formatDuration(125), '2h 5m');
      });
    });

    group('formatPracticeMode', () {
      test('should format practice modes correctly', () {
        expect(Formatters.formatPracticeMode('free'), 'Free Speech');
        expect(Formatters.formatPracticeMode('random'), 'Random Topics');
        expect(Formatters.formatPracticeMode('bullet'), 'Bullet Questions');
        expect(Formatters.formatPracticeMode('debate'), 'Debates');
        expect(Formatters.formatPracticeMode('explanation'), 'Explanations');
      });

      test('should handle case insensitive input', () {
        expect(Formatters.formatPracticeMode('FREE'), 'Free Speech');
        expect(Formatters.formatPracticeMode('Random'), 'Random Topics');
      });

      test('should return uppercase for unknown modes', () {
        expect(Formatters.formatPracticeMode('unknown'), 'UNKNOWN');
      });
    });

    group('formatDifficulty', () {
      test('should format difficulty levels correctly', () {
        expect(Formatters.formatDifficulty('relaxed'), 'Relaxed');
        expect(Formatters.formatDifficulty('moderate'), 'Moderate');
        expect(Formatters.formatDifficulty('demanding'), 'Demanding');
      });

      test('should handle case insensitive input', () {
        expect(Formatters.formatDifficulty('RELAXED'), 'Relaxed');
        expect(Formatters.formatDifficulty('Moderate'), 'Moderate');
      });

      test('should return uppercase for unknown difficulties', () {
        expect(Formatters.formatDifficulty('unknown'), 'UNKNOWN');
      });
    });

    group('formatScore', () {
      test('should format scores as percentage', () {
        expect(Formatters.formatScore(85), '85%');
        expect(Formatters.formatScore(0), '0%');
        expect(Formatters.formatScore(100), '100%');
      });
    });

    group('formatRecordingTime', () {
      test('should format recording time correctly', () {
        expect(Formatters.formatRecordingTime(const Duration(seconds: 30)), '00:30');
        expect(Formatters.formatRecordingTime(const Duration(minutes: 1, seconds: 30)), '01:30');
        expect(Formatters.formatRecordingTime(const Duration(minutes: 10, seconds: 5)), '10:05');
      });
    });

    group('formatFileSize', () {
      test('should format bytes correctly', () {
        expect(Formatters.formatFileSize(500), '500 B');
        expect(Formatters.formatFileSize(1023), '1023 B');
      });

      test('should format kilobytes correctly', () {
        expect(Formatters.formatFileSize(1024), '1.0 KB');
        expect(Formatters.formatFileSize(1536), '1.5 KB');
      });

      test('should format megabytes correctly', () {
        expect(Formatters.formatFileSize(1024 * 1024), '1.0 MB');
        expect(Formatters.formatFileSize(1536 * 1024), '1.5 MB');
      });

      test('should format gigabytes correctly', () {
        expect(Formatters.formatFileSize(1024 * 1024 * 1024), '1.0 GB');
      });
    });

    group('formatTranscript', () {
      test('should return default message for empty transcript', () {
        expect(Formatters.formatTranscript(''), 'No transcript available');
      });

      test('should trim whitespace', () {
        expect(Formatters.formatTranscript('  Hello world  '), 'Hello world');
      });

      test('should truncate long transcripts', () {
        const longText = 'This is a very long transcript that should be truncated';
        final result = Formatters.formatTranscript(longText, maxLength: 20);
        expect(result, 'This is a very long ...');
      });

      test('should not truncate short transcripts', () {
        const shortText = 'Short text';
        final result = Formatters.formatTranscript(shortText, maxLength: 20);
        expect(result, 'Short text');
      });
    });

    group('formatSuggestions', () {
      test('should return default message for empty suggestions', () {
        expect(Formatters.formatSuggestions([]), 'No suggestions available');
      });

      test('should format suggestions as bullet points', () {
        final suggestions = ['Speak slower', 'Use fewer filler words'];
        final result = Formatters.formatSuggestions(suggestions);
        expect(result, '• Speak slower\n• Use fewer filler words');
      });
    });
  });
}