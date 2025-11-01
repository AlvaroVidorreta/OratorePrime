import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('ScoreDetail', () {
    test('should create instance with correct properties', () {
      const scoreDetail = ScoreDetail(score: 85, feedback: 'Good performance');
      
      expect(scoreDetail.score, 85);
      expect(scoreDetail.feedback, 'Good performance');
    });

    test('should serialize to and from JSON correctly', () {
      const original = ScoreDetail(score: 75, feedback: 'Needs improvement');
      final json = original.toJson();
      final restored = ScoreDetail.fromJson(json);
      
      expect(restored, original);
      expect(json['score'], 75);
      expect(json['feedback'], 'Needs improvement');
    });

    test('should implement equality correctly', () {
      const detail1 = ScoreDetail(score: 80, feedback: 'Great');
      const detail2 = ScoreDetail(score: 80, feedback: 'Great');
      const detail3 = ScoreDetail(score: 70, feedback: 'Great');
      
      expect(detail1, detail2);
      expect(detail1, isNot(detail3));
    });
  });

  group('FillerWordsAnalysis', () {
    test('should create instance with correct properties', () {
      const analysis = FillerWordsAnalysis(
        count: 5,
        examples: ['eh', 'um', 'like'],
      );
      
      expect(analysis.count, 5);
      expect(analysis.examples, ['eh', 'um', 'like']);
    });

    test('should serialize to and from JSON correctly', () {
      const original = FillerWordsAnalysis(
        count: 3,
        examples: ['eh', 'um'],
      );
      final json = original.toJson();
      final restored = FillerWordsAnalysis.fromJson(json);
      
      expect(restored, original);
      expect(json['count'], 3);
      expect(json['examples'], ['eh', 'um']);
    });
  });

  group('PauseAnalysis', () {
    test('should create instance with correct properties', () {
      const analysis = PauseAnalysis(
        longPausesCount: 2,
        averageGapSeconds: 1.5,
      );
      
      expect(analysis.longPausesCount, 2);
      expect(analysis.averageGapSeconds, 1.5);
    });

    test('should serialize to and from JSON correctly', () {
      const original = PauseAnalysis(
        longPausesCount: 4,
        averageGapSeconds: 2.3,
      );
      final json = original.toJson();
      final restored = PauseAnalysis.fromJson(json);
      
      expect(restored, original);
      expect(json['longPausesCount'], 4);
      expect(json['averageGapSeconds'], 2.3);
    });
  });

  group('AnalysisResult', () {
    late AnalysisResult testResult;

    setUp(() {
      testResult = const AnalysisResult(
        overallScore: 82,
        structure: ScoreDetail(score: 80, feedback: 'Good structure'),
        clarity: ScoreDetail(score: 85, feedback: 'Clear speech'),
        fluency: ScoreDetail(score: 80, feedback: 'Smooth flow'),
        fillerWords: FillerWordsAnalysis(count: 3, examples: ['eh', 'um']),
        pauses: PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.2),
        suggestions: ['Speak slower', 'Use fewer filler words'],
      );
    });

    test('should create instance with all properties', () {
      expect(testResult.overallScore, 82);
      expect(testResult.structure.score, 80);
      expect(testResult.clarity.score, 85);
      expect(testResult.fluency.score, 80);
      expect(testResult.fillerWords.count, 3);
      expect(testResult.pauses.longPausesCount, 2);
      expect(testResult.suggestions.length, 2);
    });

    test('should serialize to JSON correctly', () {
      final json = testResult.toJson();
      
      expect(json['overallScore'], 82);
      expect((json['structure'] as Map)['score'], 80);
      expect((json['structure'] as Map)['feedback'], 'Good structure');
      expect((json['clarity'] as Map)['score'], 85);
      expect((json['fluency'] as Map)['score'], 80);
      expect((json['fillerWords'] as Map)['count'], 3);
      expect((json['pauses'] as Map)['longPausesCount'], 2);
      expect(json['suggestions'], ['Speak slower', 'Use fewer filler words']);
    });

    test('should handle complex JSON structure', () {
      final complexJson = {
        'overallScore': 90,
        'structure': {'score': 88, 'feedback': 'Excellent structure'},
        'clarity': {'score': 92, 'feedback': 'Very clear'},
        'fluency': {'score': 89, 'feedback': 'Fluent speech'},
        'fillerWords': {'count': 1, 'examples': ['um']},
        'pauses': {'longPausesCount': 0, 'averageGapSeconds': 0.8},
        'suggestions': ['Keep up the good work'],
      };
      
      final result = AnalysisResult.fromJson(complexJson);
      expect(result.overallScore, 90);
      expect(result.structure.feedback, 'Excellent structure');
      expect(result.fillerWords.examples, ['um']);
    });
  });
}