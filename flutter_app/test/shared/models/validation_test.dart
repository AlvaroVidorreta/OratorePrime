import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('ValidationUtils', () {
    group('isValidAudioData', () {
      test('should return true for valid base64 audio data', () {
        const validData = 'UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2/LDciUFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBSuBzvLZiTYIG2m98OScTgwOUarm7blmGgU7k9n1unEiBC13yO/eizEIHWq+8+OWT';
        expect(ValidationUtils.isValidAudioData(validData), true);
      });

      test('should return false for empty or short data', () {
        expect(ValidationUtils.isValidAudioData(''), false);
        expect(ValidationUtils.isValidAudioData('short'), false);
      });

      test('should return false for invalid base64', () {
        expect(ValidationUtils.isValidAudioData('invalid@#\$%'), false);
      });
    });

    group('isValidTopic', () {
      test('should return true for valid topics', () {
        expect(ValidationUtils.isValidTopic('Technology trends'), true);
        expect(ValidationUtils.isValidTopic('Climate change'), true);
      });

      test('should return false for invalid topics', () {
        expect(ValidationUtils.isValidTopic(null), false);
        expect(ValidationUtils.isValidTopic(''), false);
        expect(ValidationUtils.isValidTopic('  '), false);
        expect(ValidationUtils.isValidTopic('ab'), false);
      });
    });

    group('isValidScore', () {
      test('should return true for valid scores', () {
        expect(ValidationUtils.isValidScore(0), true);
        expect(ValidationUtils.isValidScore(50), true);
        expect(ValidationUtils.isValidScore(100), true);
      });

      test('should return false for invalid scores', () {
        expect(ValidationUtils.isValidScore(-1), false);
        expect(ValidationUtils.isValidScore(101), false);
      });
    });
  });

  group('ValidationResult', () {
    test('should create valid result', () {
      final result = ValidationResult.valid();
      expect(result.isValid, true);
      expect(result.errors, isEmpty);
    });

    test('should create invalid result with errors', () {
      final result = ValidationResult.invalid(['Error 1', 'Error 2']);
      expect(result.isValid, false);
      expect(result.errors, ['Error 1', 'Error 2']);
    });
  });
}