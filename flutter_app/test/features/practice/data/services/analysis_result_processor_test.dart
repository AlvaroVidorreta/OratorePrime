import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/features/practice/data/services/analysis_result_processor.dart';
import 'package:oratore/shared/models/models.dart';
import '../../../../test_utils/test_helpers.dart';

void main() {
  group('AnalysisResultProcessor', () {
    late AnalysisResultProcessor processor;

    setUp(() {
      processor = AnalysisResultProcessor();
    });

    group('processAnalysisResult', () {
      const testTranscript = 'Este es un discurso de prueba para analizar la retórica y evaluar la calidad del habla.';

      final validRawData = {
        'overallScore': 75,
        'structure': {'score': 80, 'feedback': 'Good structure'},
        'clarity': {'score': 70, 'feedback': 'Clear speech'},
        'fluency': {'score': 75, 'feedback': 'Good fluency'},
        'suggestions': ['Practice more', 'Speak slower'],
      };

      test('should successfully process valid analysis data', () {
        // Act
        final result = processor.processAnalysisResult(
          validRawData,
          transcript: testTranscript,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.overallScore, equals(75));
        expect(result.structure.score, equals(80));
        expect(result.structure.feedback, equals('Good structure'));
        expect(result.clarity.score, equals(70));
        expect(result.fluency.score, equals(75));
        expect(result.suggestions.length, greaterThanOrEqualTo(2));
        expect(result.fillerWords, isA<FillerWordsAnalysis>());
        expect(result.pauses, isA<PauseAnalysis>());
      });

      test('should validate and clamp scores to valid range', () {
        // Arrange
        final invalidScoreData = {
          'overallScore': 150, // Invalid: > 100
          'structure': {'score': -10, 'feedback': 'Test'}, // Invalid: < 0
          'clarity': {'score': 200, 'feedback': 'Test'}, // Invalid: > 100
          'fluency': {'score': 50.7, 'feedback': 'Test'}, // Valid: should round
          'suggestions': ['Test suggestion'],
        };

        // Act
        final result = processor.processAnalysisResult(
          invalidScoreData,
          transcript: testTranscript,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.overallScore, equals(100)); // Clamped to 100
        expect(result.structure.score, equals(0)); // Clamped to 0
        expect(result.clarity.score, equals(100)); // Clamped to 100
        expect(result.fluency.score, equals(51)); // Rounded and valid
      });

      test('should handle string score values', () {
        // Arrange
        final stringScoreData = {
          'overallScore': '85',
          'structure': {'score': '90', 'feedback': 'Good structure'},
          'clarity': {'score': '80', 'feedback': 'Clear speech'},
          'fluency': {'score': '85', 'feedback': 'Good fluency'},
          'suggestions': ['Practice more'],
        };

        // Act
        final result = processor.processAnalysisResult(
          stringScoreData,
          transcript: testTranscript,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.overallScore, equals(85));
        expect(result.structure.score, equals(90));
        expect(result.clarity.score, equals(80));
        expect(result.fluency.score, equals(85));
      });

      test('should throw exception for missing required fields', () {
        // Arrange
        final incompleteData = {
          'overallScore': 75,
          'structure': {'score': 80, 'feedback': 'Good structure'},
          // Missing clarity and fluency
          'suggestions': ['Practice more'],
        };

        // Act & Assert
        expect(
          () => processor.processAnalysisResult(
            incompleteData,
            transcript: testTranscript,
            mode: PracticeMode.free,
            difficulty: DifficultyLevel.moderate,
          ),
          throwsA(isA<AnalysisProcessingException>()),
        );
      });

      test('should throw exception for invalid score format', () {
        // Arrange
        final invalidData = {
          'overallScore': 'invalid',
          'structure': {'score': 80, 'feedback': 'Good structure'},
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 75, 'feedback': 'Good fluency'},
          'suggestions': ['Practice more'],
        };

        // Act & Assert
        expect(
          () => processor.processAnalysisResult(
            invalidData,
            transcript: testTranscript,
            mode: PracticeMode.free,
            difficulty: DifficultyLevel.moderate,
          ),
          throwsA(isA<AnalysisProcessingException>()),
        );
      });

      test('should throw exception for empty feedback', () {
        // Arrange
        final emptyFeedbackData = {
          'overallScore': 75,
          'structure': {'score': 80, 'feedback': ''},
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 75, 'feedback': 'Good fluency'},
          'suggestions': ['Practice more'],
        };

        // Act & Assert
        expect(
          () => processor.processAnalysisResult(
            emptyFeedbackData,
            transcript: testTranscript,
            mode: PracticeMode.free,
            difficulty: DifficultyLevel.moderate,
          ),
          throwsA(isA<AnalysisProcessingException>()),
        );
      });

      test('should throw exception for invalid suggestions format', () {
        // Arrange
        final invalidSuggestionsData = {
          'overallScore': 75,
          'structure': {'score': 80, 'feedback': 'Good structure'},
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 75, 'feedback': 'Good fluency'},
          'suggestions': 'Not a list',
        };

        // Act & Assert
        expect(
          () => processor.processAnalysisResult(
            invalidSuggestionsData,
            transcript: testTranscript,
            mode: PracticeMode.free,
            difficulty: DifficultyLevel.moderate,
          ),
          throwsA(isA<AnalysisProcessingException>()),
        );
      });

      test('should throw exception for empty suggestions', () {
        // Arrange
        final emptySuggestionsData = {
          'overallScore': 75,
          'structure': {'score': 80, 'feedback': 'Good structure'},
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 75, 'feedback': 'Good fluency'},
          'suggestions': [],
        };

        // Act & Assert
        expect(
          () => processor.processAnalysisResult(
            emptySuggestionsData,
            transcript: testTranscript,
            mode: PracticeMode.free,
            difficulty: DifficultyLevel.moderate,
          ),
          throwsA(isA<AnalysisProcessingException>()),
        );
      });
    });

    group('filler words analysis', () {
      test('should detect common filler words', () {
        // Arrange
        const transcriptWithFillers = 'Um, este es, eh, un discurso con, like, palabras de relleno, you know.';
        final rawData = {
          'overallScore': 60,
          'structure': {'score': 65, 'feedback': 'Needs improvement'},
          'clarity': {'score': 55, 'feedback': 'Unclear at times'},
          'fluency': {'score': 60, 'feedback': 'Interrupted flow'},
          'suggestions': ['Reduce filler words'],
        };

        // Act
        final result = processor.processAnalysisResult(
          rawData,
          transcript: transcriptWithFillers,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.fillerWords.count, greaterThan(0));
        expect(result.fillerWords.examples, isNotEmpty);
        expect(result.fillerWords.examples, contains('um'));
        expect(result.fillerWords.examples, contains('eh'));
        expect(result.fillerWords.examples, contains('like'));
      });

      test('should handle transcript without filler words', () {
        // Arrange
        const cleanTranscript = 'Este es un discurso limpio sin palabras de relleno.';
        final rawData = {
          'overallScore': 85,
          'structure': {'score': 90, 'feedback': 'Excellent structure'},
          'clarity': {'score': 85, 'feedback': 'Very clear'},
          'fluency': {'score': 80, 'feedback': 'Smooth delivery'},
          'suggestions': ['Keep up the good work'],
        };

        // Act
        final result = processor.processAnalysisResult(
          rawData,
          transcript: cleanTranscript,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.fillerWords.count, equals(0));
        expect(result.fillerWords.examples, isEmpty);
      });

      test('should limit filler word examples to 5', () {
        // Arrange
        const transcriptWithManyFillers = 'Um, eh, like, you know, basically, actually, sort of, kind of, um, eh, like.';
        final rawData = {
          'overallScore': 50,
          'structure': {'score': 55, 'feedback': 'Poor structure'},
          'clarity': {'score': 45, 'feedback': 'Very unclear'},
          'fluency': {'score': 50, 'feedback': 'Heavily interrupted'},
          'suggestions': ['Eliminate filler words'],
        };

        // Act
        final result = processor.processAnalysisResult(
          rawData,
          transcript: transcriptWithManyFillers,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.fillerWords.count, greaterThan(5));
        expect(result.fillerWords.examples.length, lessThanOrEqualTo(5));
      });
    });

    group('pause analysis', () {
      test('should analyze pauses in transcript', () {
        // Arrange
        const transcriptWithPauses = 'Este es un discurso. Con muchas pausas. Y oraciones cortas. Para analizar.';
        final rawData = {
          'overallScore': 70,
          'structure': {'score': 75, 'feedback': 'Good structure'},
          'clarity': {'score': 70, 'feedback': 'Clear but choppy'},
          'fluency': {'score': 65, 'feedback': 'Too many pauses'},
          'suggestions': ['Connect ideas more smoothly'],
        };

        // Act
        final result = processor.processAnalysisResult(
          rawData,
          transcript: transcriptWithPauses,
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.pauses, isA<PauseAnalysis>());
        expect(result.pauses.longPausesCount, greaterThanOrEqualTo(0));
        expect(result.pauses.averageGapSeconds, greaterThanOrEqualTo(0));
      });

      test('should handle empty transcript for pause analysis', () {
        // Arrange
        final rawData = {
          'overallScore': 0,
          'structure': {'score': 0, 'feedback': 'No content'},
          'clarity': {'score': 0, 'feedback': 'No speech'},
          'fluency': {'score': 0, 'feedback': 'No flow'},
          'suggestions': ['Provide content'],
        };

        // Act
        final result = processor.processAnalysisResult(
          rawData,
          transcript: '',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.pauses.longPausesCount, equals(0));
        expect(result.pauses.averageGapSeconds, equals(0));
      });
    });

    group('quality assurance', () {
      test('should correct inconsistent overall score', () {
        // Arrange
        final inconsistentData = {
          'overallScore': 50, // Inconsistent with individual scores
          'structure': {'score': 80, 'feedback': 'Good structure'},
          'clarity': {'score': 85, 'feedback': 'Clear speech'},
          'fluency': {'score': 90, 'feedback': 'Excellent fluency'},
          'suggestions': ['Keep up the good work'],
        };

        // Act
        final result = processor.processAnalysisResult(
          inconsistentData,
          transcript: 'Test transcript',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        // Overall score should be adjusted to be closer to the average of individual scores
        expect(result.overallScore, greaterThan(50));
        expect(result.overallScore, closeTo(85, 15)); // Within reasonable range of average
      });

      test('should enhance short feedback', () {
        // Arrange
        final shortFeedbackData = {
          'overallScore': 75,
          'structure': {'score': 80, 'feedback': 'OK'}, // Too short
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 75, 'feedback': 'Good fluency'},
          'suggestions': ['Practice more'],
        };

        // Act
        final result = processor.processAnalysisResult(
          shortFeedbackData,
          transcript: 'Test transcript for analysis',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.structure.feedback.length, greaterThan(20));
        expect(result.structure.feedback, isNot(equals('OK')));
      });

      test('should ensure minimum number of suggestions', () {
        // Arrange
        final fewSuggestionsData = {
          'overallScore': 60,
          'structure': {'score': 65, 'feedback': 'Needs improvement'},
          'clarity': {'score': 55, 'feedback': 'Unclear at times'},
          'fluency': {'score': 60, 'feedback': 'Choppy delivery'},
          'suggestions': ['Practice'], // Only one suggestion
        };

        // Act
        final result = processor.processAnalysisResult(
          fewSuggestionsData,
          transcript: 'Test transcript for analysis',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.suggestions.length, greaterThanOrEqualTo(3));
      });

      test('should make suggestions actionable', () {
        // Arrange
        final nonActionableData = {
          'overallScore': 70,
          'structure': {'score': 75, 'feedback': 'Good structure'},
          'clarity': {'score': 70, 'feedback': 'Clear speech'},
          'fluency': {'score': 65, 'feedback': 'Good fluency'},
          'suggestions': ['Your speech is unclear'], // Not actionable
        };

        // Act
        final result = processor.processAnalysisResult(
          nonActionableData,
          transcript: 'Test transcript for analysis',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.moderate,
        );

        // Assert
        expect(result.suggestions.first, anyOf([
          startsWith('Try to'),
          startsWith('Consider'),
          startsWith('Practice'),
          startsWith('Focus'),
          startsWith('Work'),
          contains('practice'),
          contains('try'),
          contains('consider'),
        ]));
      });

      test('should limit suggestions to 5', () {
        // Arrange
        final manySuggestionsData = {
          'overallScore': 50,
          'structure': {'score': 55, 'feedback': 'Poor structure'},
          'clarity': {'score': 45, 'feedback': 'Very unclear'},
          'fluency': {'score': 50, 'feedback': 'Choppy delivery'},
          'suggestions': List.generate(10, (i) => 'Suggestion ${i + 1}'),
        };

        // Act
        final result = processor.processAnalysisResult(
          manySuggestionsData,
          transcript: 'Test transcript for analysis',
          mode: PracticeMode.free,
          difficulty: DifficultyLevel.demanding,
        );

        // Assert
        expect(result.suggestions.length, lessThanOrEqualTo(5));
      });
    });

    group('calculatePerformanceMetrics', () {
      test('should calculate basic metrics correctly', () {
        // Arrange
        const transcript = 'Este es un discurso de prueba. Tiene varias oraciones. Para calcular métricas.';
        final analysisResult = AnalysisResult(
          overallScore: 75,
          structure: const ScoreDetail(score: 80, feedback: 'Good structure'),
          clarity: const ScoreDetail(score: 70, feedback: 'Clear speech'),
          fluency: const ScoreDetail(score: 75, feedback: 'Good fluency'),
          fillerWords: const FillerWordsAnalysis(count: 2, examples: ['um']),
          pauses: const PauseAnalysis(longPausesCount: 3, averageGapSeconds: 1.2),
          suggestions: const ['Practice more'],
        );

        // Act
        final metrics = processor.calculatePerformanceMetrics(analysisResult, transcript);

        // Assert
        expect(metrics['wordCount'], greaterThan(0));
        expect(metrics['sentenceCount'], greaterThan(0));
        expect(metrics['averageWordsPerSentence'], greaterThan(0));
        expect(metrics['fillerWordRatio'], greaterThanOrEqualTo(0));
        expect(metrics['overallGrade'], isA<String>());
        expect(metrics['scoreDistribution'], isA<Map>());
      });

      test('should calculate correct letter grades', () {
        // Test different score ranges
        final testCases = [
          (95, 'A'),
          (85, 'B'),
          (75, 'C'),
          (65, 'D'),
          (45, 'F'),
        ];

        for (final (score, expectedGrade) in testCases) {
          final result = AnalysisResult(
            overallScore: score,
            structure: const ScoreDetail(score: 80, feedback: 'Test'),
            clarity: const ScoreDetail(score: 80, feedback: 'Test'),
            fluency: const ScoreDetail(score: 80, feedback: 'Test'),
            fillerWords: const FillerWordsAnalysis(count: 0, examples: []),
            pauses: const PauseAnalysis(longPausesCount: 0, averageGapSeconds: 0),
            suggestions: const ['Test'],
          );

          final metrics = processor.calculatePerformanceMetrics(result, 'Test transcript');
          expect(metrics['overallGrade'], equals(expectedGrade));
        }
      });

      test('should handle empty transcript', () {
        // Arrange
        final analysisResult = AnalysisResult(
          overallScore: 0,
          structure: const ScoreDetail(score: 0, feedback: 'No content'),
          clarity: const ScoreDetail(score: 0, feedback: 'No speech'),
          fluency: const ScoreDetail(score: 0, feedback: 'No flow'),
          fillerWords: const FillerWordsAnalysis(count: 0, examples: []),
          pauses: const PauseAnalysis(longPausesCount: 0, averageGapSeconds: 0),
          suggestions: const ['Provide content'],
        );

        // Act
        final metrics = processor.calculatePerformanceMetrics(analysisResult, '');

        // Assert
        expect(metrics['wordCount'], equals(0));
        expect(metrics['sentenceCount'], equals(0));
        expect(metrics['averageWordsPerSentence'], equals(0));
        expect(metrics['fillerWordRatio'], equals(0));
      });
    });
  });
}