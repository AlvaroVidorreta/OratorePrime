import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/core/network/gemini_api_client.dart';
import 'package:oratore/features/practice/data/services/transcription_service.dart';
import 'package:oratore/features/practice/data/services/rhetoric_analysis_service.dart';
import 'package:oratore/features/practice/data/services/analysis_result_processor.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('AI Services Basic Tests', () {
    test('should create GeminiApiClient instance', () {
      // Act
      final client = GeminiApiClient(apiKey: 'test-key');
      
      // Assert
      expect(client, isA<GeminiApiClient>());
      
      // Cleanup
      client.close();
    });

    test('should create TranscriptionService instance', () {
      // Arrange
      final apiClient = GeminiApiClient(apiKey: 'test-key');
      
      // Act
      final service = TranscriptionService(apiClient: apiClient);
      
      // Assert
      expect(service, isA<TranscriptionService>());
      expect(service.getSupportedFormats(), isNotEmpty);
      expect(service.isFormatSupported('audio/webm'), isTrue);
      expect(service.isFormatSupported('video/mp4'), isFalse);
      
      // Cleanup
      apiClient.close();
    });

    test('should create RhetoricAnalysisService instance', () {
      // Arrange
      final apiClient = GeminiApiClient(apiKey: 'test-key');
      
      // Act
      final service = RhetoricAnalysisService(apiClient: apiClient);
      
      // Assert
      expect(service, isA<RhetoricAnalysisService>());
      
      // Cleanup
      apiClient.close();
    });

    test('should create AnalysisResultProcessor instance', () {
      // Act
      final processor = AnalysisResultProcessor();
      
      // Assert
      expect(processor, isA<AnalysisResultProcessor>());
    });

    test('should process valid analysis result', () {
      // Arrange
      final processor = AnalysisResultProcessor();
      final validData = {
        'overallScore': 75,
        'structure': {'score': 80, 'feedback': 'Good structure'},
        'clarity': {'score': 70, 'feedback': 'Clear speech'},
        'fluency': {'score': 75, 'feedback': 'Good fluency'},
        'suggestions': ['Practice more', 'Speak slower'],
      };
      const transcript = 'Este es un discurso de prueba para analizar.';

      // Act
      final result = processor.processAnalysisResult(
        validData,
        transcript: transcript,
        mode: PracticeMode.free,
        difficulty: DifficultyLevel.moderate,
      );

      // Assert
      expect(result, isA<AnalysisResult>());
      expect(result.overallScore, equals(75));
      expect(result.structure.score, equals(80));
      expect(result.clarity.score, equals(70));
      expect(result.fluency.score, equals(75));
      expect(result.suggestions.length, greaterThanOrEqualTo(2));
      expect(result.fillerWords, isA<FillerWordsAnalysis>());
      expect(result.pauses, isA<PauseAnalysis>());
    });

    test('should calculate performance metrics', () {
      // Arrange
      final processor = AnalysisResultProcessor();
      final analysisResult = AnalysisResult(
        overallScore: 85,
        structure: const ScoreDetail(score: 90, feedback: 'Excellent structure'),
        clarity: const ScoreDetail(score: 80, feedback: 'Clear speech'),
        fluency: const ScoreDetail(score: 85, feedback: 'Good fluency'),
        fillerWords: const FillerWordsAnalysis(count: 2, examples: ['um']),
        pauses: const PauseAnalysis(longPausesCount: 3, averageGapSeconds: 1.2),
        suggestions: const ['Keep up the good work'],
      );
      const transcript = 'Este es un discurso de prueba. Tiene varias oraciones.';

      // Act
      final metrics = processor.calculatePerformanceMetrics(analysisResult, transcript);

      // Assert
      expect(metrics, isA<Map<String, dynamic>>());
      expect(metrics['wordCount'], greaterThan(0));
      expect(metrics['sentenceCount'], greaterThan(0));
      expect(metrics['overallGrade'], equals('B'));
      expect(metrics['scoreDistribution'], isA<Map>());
    });

    test('should get analysis insights', () {
      // Arrange
      final service = RhetoricAnalysisService(
        apiClient: GeminiApiClient(apiKey: 'test-key'),
      );
      final analysisResult = AnalysisResult(
        overallScore: 85,
        structure: const ScoreDetail(score: 90, feedback: 'Excellent structure'),
        clarity: const ScoreDetail(score: 80, feedback: 'Clear speech'),
        fluency: const ScoreDetail(score: 85, feedback: 'Good fluency'),
        fillerWords: const FillerWordsAnalysis(count: 0, examples: []),
        pauses: const PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.0),
        suggestions: const ['Keep up the good work'],
      );

      // Act
      final insights = service.getAnalysisInsights(analysisResult);

      // Assert
      expect(insights, isA<List<String>>());
      expect(insights, isNotEmpty);
      expect(insights.first, contains('Excellent overall performance'));
      expect(insights, anyElement(contains('strongest area is structure')));
      expect(insights, anyElement(contains('Great job maintaining clean speech')));
    });
  });
}