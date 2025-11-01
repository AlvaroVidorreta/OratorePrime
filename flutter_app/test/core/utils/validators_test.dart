import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('required', () {
      test('should return error message when value is null', () {
        final result = Validators.required(null);
        expect(result, 'This field is required');
      });

      test('should return error message when value is empty', () {
        final result = Validators.required('');
        expect(result, 'This field is required');
      });

      test('should return error message when value is only whitespace', () {
        final result = Validators.required('   ');
        expect(result, 'This field is required');
      });

      test('should return null when value is valid', () {
        final result = Validators.required('valid input');
        expect(result, null);
      });

      test('should use custom field name in error message', () {
        final result = Validators.required(null, fieldName: 'Topic');
        expect(result, 'Topic is required');
      });
    });

    group('validateTopic', () {
      test('should return error when topic is null', () {
        final result = Validators.validateTopic(null);
        expect(result, 'Please enter a topic for your speech');
      });

      test('should return error when topic is empty', () {
        final result = Validators.validateTopic('');
        expect(result, 'Please enter a topic for your speech');
      });

      test('should return error when topic is too short', () {
        final result = Validators.validateTopic('ab');
        expect(result, 'Topic must be at least 3 characters long');
      });

      test('should return error when topic is too long', () {
        final longTopic = 'a' * 101;
        final result = Validators.validateTopic(longTopic);
        expect(result, 'Topic must be less than 100 characters');
      });

      test('should return null when topic is valid', () {
        final result = Validators.validateTopic('Climate change');
        expect(result, null);
      });
    });

    group('validateDuration', () {
      test('should return error when duration is null', () {
        final result = Validators.validateDuration(null);
        expect(result, 'Please select a practice duration');
      });

      test('should return error when duration is invalid', () {
        final result = Validators.validateDuration(7);
        expect(result, 'Invalid duration selected');
      });

      test('should return null when duration is valid', () {
        final result = Validators.validateDuration(5);
        expect(result, null);
      });
    });

    group('validateDifficulty', () {
      test('should return error when difficulty is null', () {
        final result = Validators.validateDifficulty(null);
        expect(result, 'Please select a difficulty level');
      });

      test('should return error when difficulty is empty', () {
        final result = Validators.validateDifficulty('');
        expect(result, 'Please select a difficulty level');
      });

      test('should return error when difficulty is invalid', () {
        final result = Validators.validateDifficulty('invalid');
        expect(result, 'Invalid difficulty level selected');
      });

      test('should return null when difficulty is valid', () {
        final result = Validators.validateDifficulty('moderate');
        expect(result, null);
      });

      test('should handle case insensitive input', () {
        final result = Validators.validateDifficulty('RELAXED');
        expect(result, null);
      });
    });

    group('validatePracticeMode', () {
      test('should return error when mode is null', () {
        final result = Validators.validatePracticeMode(null);
        expect(result, 'Please select a practice mode');
      });

      test('should return error when mode is empty', () {
        final result = Validators.validatePracticeMode('');
        expect(result, 'Please select a practice mode');
      });

      test('should return error when mode is invalid', () {
        final result = Validators.validatePracticeMode('invalid');
        expect(result, 'Invalid practice mode selected');
      });

      test('should return null when mode is valid', () {
        final result = Validators.validatePracticeMode('free');
        expect(result, null);
      });
    });

    group('validateSessionId', () {
      test('should return error when session ID is null', () {
        final result = Validators.validateSessionId(null);
        expect(result, 'Session ID is required');
      });

      test('should return error when session ID is empty', () {
        final result = Validators.validateSessionId('');
        expect(result, 'Session ID is required');
      });

      test('should return error when session ID format is invalid', () {
        final result = Validators.validateSessionId('invalid-uuid');
        expect(result, 'Invalid session ID format');
      });

      test('should return null when session ID is valid UUID', () {
        final result = Validators.validateSessionId('123e4567-e89b-12d3-a456-426614174000');
        expect(result, null);
      });
    });

    group('validateAudioData', () {
      test('should return error when audio data is null', () {
        final result = Validators.validateAudioData(null);
        expect(result, 'Audio data is required');
      });

      test('should return error when audio data is empty', () {
        final result = Validators.validateAudioData('');
        expect(result, 'Audio data is required');
      });

      test('should return error when audio data is too short', () {
        final result = Validators.validateAudioData('short');
        expect(result, 'Audio data appears to be too short');
      });

      test('should return null when audio data is valid', () {
        final validBase64 = 'UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2/LDciUFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBSuBzvLZiTYIG2m98OScTgwOUarm7blmGgU7k9n1unEiBC13yO/eizEIHWq+8+OWT';
        final result = Validators.validateAudioData(validBase64);
        expect(result, null);
      });
    });
  });
}