import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('PracticeMode', () {
    test('should have correct values and properties', () {
      expect(PracticeMode.free.value, 'free');
      expect(PracticeMode.free.title, 'Práctica Libre');
      expect(PracticeMode.free.requiresTopic, true);
      
      expect(PracticeMode.random.value, 'random');
      expect(PracticeMode.random.requiresTopic, false);
      
      expect(PracticeMode.bullet.value, 'bullet');
      expect(PracticeMode.debate.value, 'debate');
      expect(PracticeMode.explanation.value, 'explanation');
    });

    test('should convert from string correctly', () {
      expect(PracticeMode.fromString('free'), PracticeMode.free);
      expect(PracticeMode.fromString('random'), PracticeMode.random);
      expect(PracticeMode.fromString('bullet'), PracticeMode.bullet);
      expect(PracticeMode.fromString('debate'), PracticeMode.debate);
      expect(PracticeMode.fromString('explanation'), PracticeMode.explanation);
    });

    test('should throw error for invalid string', () {
      expect(() => PracticeMode.fromString('invalid'), throwsArgumentError);
    });

    test('should convert to JSON correctly', () {
      expect(PracticeMode.free.toJson(), 'free');
      expect(PracticeMode.random.toJson(), 'random');
    });
  });

  group('DifficultyLevel', () {
    test('should have correct values and properties', () {
      expect(DifficultyLevel.relaxed.value, 'relaxed');
      expect(DifficultyLevel.relaxed.label, 'Relajado');
      
      expect(DifficultyLevel.moderate.value, 'moderate');
      expect(DifficultyLevel.moderate.label, 'Moderado');
      
      expect(DifficultyLevel.demanding.value, 'demanding');
      expect(DifficultyLevel.demanding.label, 'Exigente');
    });

    test('should convert from string correctly', () {
      expect(DifficultyLevel.fromString('relaxed'), DifficultyLevel.relaxed);
      expect(DifficultyLevel.fromString('moderate'), DifficultyLevel.moderate);
      expect(DifficultyLevel.fromString('demanding'), DifficultyLevel.demanding);
    });

    test('should throw error for invalid string', () {
      expect(() => DifficultyLevel.fromString('invalid'), throwsArgumentError);
    });

    test('should convert to JSON correctly', () {
      expect(DifficultyLevel.relaxed.toJson(), 'relaxed');
      expect(DifficultyLevel.moderate.toJson(), 'moderate');
    });
  });

  group('SessionDuration', () {
    test('should have correct values and properties', () {
      expect(SessionDuration.short.value, '3');
      expect(SessionDuration.short.label, '3 min');
      expect(SessionDuration.short.seconds, 180);
      
      expect(SessionDuration.medium.value, '5');
      expect(SessionDuration.medium.seconds, 300);
      
      expect(SessionDuration.long.value, '10');
      expect(SessionDuration.long.seconds, 600);
    });

    test('should convert from string correctly', () {
      expect(SessionDuration.fromString('3'), SessionDuration.short);
      expect(SessionDuration.fromString('5'), SessionDuration.medium);
      expect(SessionDuration.fromString('10'), SessionDuration.long);
    });

    test('should throw error for invalid string', () {
      expect(() => SessionDuration.fromString('invalid'), throwsArgumentError);
    });

    test('should convert to JSON correctly', () {
      expect(SessionDuration.short.toJson(), '3');
      expect(SessionDuration.medium.toJson(), '5');
    });
  });
}