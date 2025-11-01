import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('PracticeSession', () {
    late PracticeSession testSession;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15, 10, 30);
      testSession = PracticeSession(
        id: 'test-id-123',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Test topic',
        transcript: 'This is a test transcript',
        feedback: const AnalysisResult(
          overallScore: 85,
          structure: ScoreDetail(score: 80, feedback: 'Good structure'),
          clarity: ScoreDetail(score: 90, feedback: 'Very clear'),
          fluency: ScoreDetail(score: 85, feedback: 'Smooth delivery'),
          fillerWords: FillerWordsAnalysis(count: 2, examples: ['um']),
          pauses: PauseAnalysis(longPausesCount: 1, averageGapSeconds: 1.0),
          suggestions: ['Great job!'],
        ),
        createdAt: testDate,
      );
    });

    test('should create instance with all properties', () {
      expect(testSession.id, 'test-id-123');
      expect(testSession.mode, PracticeMode.free);
      expect(testSession.duration, SessionDuration.medium);
      expect(testSession.difficulty, DifficultyLevel.moderate);
      expect(testSession.topic, 'Test topic');
      expect(testSession.transcript, 'This is a test transcript');
      expect(testSession.feedback?.overallScore, 85);
      expect(testSession.createdAt, testDate);
    });

    test('should serialize basic properties to JSON correctly', () {
      final simpleSession = PracticeSession(
        id: 'simple-id',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Simple topic',
        createdAt: testDate,
      );
      
      final json = simpleSession.toJson();
      expect(json['id'], 'simple-id');
      expect(json['mode'], 'free');
      expect(json['duration'], '5');
      expect(json['difficulty'], 'moderate');
      expect(json['topic'], 'Simple topic');
    });

    test('should deserialize from JSON correctly', () {
      final jsonData = {
        'id': 'json-id',
        'mode': 'random',
        'duration': '3',
        'difficulty': 'demanding',
        'topic': 'JSON topic',
        'createdAt': testDate.toIso8601String(),
      };
      
      final session = PracticeSession.fromJson(jsonData);
      expect(session.id, 'json-id');
      expect(session.mode, PracticeMode.random);
      expect(session.duration, SessionDuration.short);
      expect(session.difficulty, DifficultyLevel.demanding);
      expect(session.topic, 'JSON topic');
    });

    test('should create copyWith correctly', () {
      final updated = testSession.copyWith(
        transcript: 'Updated transcript',
        topic: 'Updated topic',
      );
      
      expect(updated.id, testSession.id);
      expect(updated.mode, testSession.mode);
      expect(updated.transcript, 'Updated transcript');
      expect(updated.topic, 'Updated topic');
      expect(updated.feedback, testSession.feedback);
    });

    test('should check completion status correctly', () {
      expect(testSession.isCompleted, true);
      
      final incompleteSession = PracticeSession(
        id: 'incomplete-id',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        createdAt: testDate,
      );
      expect(incompleteSession.isCompleted, false);
      
      final partialSession = PracticeSession(
        id: 'partial-id',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        transcript: 'Has transcript but no feedback',
        createdAt: testDate,
      );
      expect(partialSession.isCompleted, false);
    });

    test('should provide duration utilities', () {
      expect(testSession.durationInSeconds, 300);
      expect(testSession.formattedDuration, '5 min');
      
      final shortSession = testSession.copyWith(duration: SessionDuration.short);
      expect(shortSession.durationInSeconds, 180);
      expect(shortSession.formattedDuration, '3 min');
    });

    test('should handle session without optional fields', () {
      final minimalSession = PracticeSession(
        id: 'minimal-id',
        mode: PracticeMode.random,
        duration: SessionDuration.short,
        difficulty: DifficultyLevel.relaxed,
        createdAt: testDate,
      );
      
      expect(minimalSession.topic, null);
      expect(minimalSession.transcript, null);
      expect(minimalSession.feedback, null);
      expect(minimalSession.isCompleted, false);
      
      final json = minimalSession.toJson();
      final restored = PracticeSession.fromJson(json);
      expect(restored, minimalSession);
    });

    test('should implement equality correctly', () {
      final session1 = PracticeSession(
        id: 'same-id',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        createdAt: testDate,
      );
      
      final session2 = PracticeSession(
        id: 'same-id',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        createdAt: testDate,
      );
      
      final session3 = session1.copyWith(id: 'different-id');
      
      expect(session1, session2);
      expect(session1, isNot(session3));
    });
  });
}