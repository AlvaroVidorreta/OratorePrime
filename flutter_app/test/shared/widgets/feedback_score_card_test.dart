import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/widgets/feedback_score_card.dart';
import 'package:oratore/shared/models/analysis_result.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('FeedbackScoreCard Widget Tests', () {
    late AnalysisResult mockAnalysisResult;

    setUp(() {
      mockAnalysisResult = AnalysisResult(
        overallScore: 85,
        structure: const ScoreDetail(score: 80, feedback: 'Good structure'),
        clarity: const ScoreDetail(score: 90, feedback: 'Very clear'),
        fluency: const ScoreDetail(score: 85, feedback: 'Good fluency'),
        fillerWords: const FillerWordsAnalysis(
          count: 3,
          examples: ['um', 'uh'],
        ),
        pauses: const PauseAnalysis(
          longPausesCount: 2,
          averageGapSeconds: 1.2,
        ),
        suggestions: const ['Practice more', 'Speak slower'],
      );
    });

    testWidgets('renders correctly with analysis result', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('Análisis de Resultados'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
      expect(find.text('85'), findsOneWidget);
      expect(find.text('Estructura'), findsOneWidget);
      expect(find.text('Claridad'), findsOneWidget);
      expect(find.text('Fluidez'), findsOneWidget);
    });

    testWidgets('displays correct score labels', (WidgetTester tester) async {
      // Test different score ranges
      final testCases = [
        (95, 'Excelente'),
        (85, 'Muy Bueno'),
        (75, 'Bueno'),
        (65, 'Regular'),
        (45, 'Necesita Mejora'),
        (25, 'Requiere Práctica'),
      ];

      for (final (score, expectedLabel) in testCases) {
        final testResult = AnalysisResult(
          overallScore: score,
          structure: mockAnalysisResult.structure,
          clarity: mockAnalysisResult.clarity,
          fluency: mockAnalysisResult.fluency,
          fillerWords: mockAnalysisResult.fillerWords,
          pauses: mockAnalysisResult.pauses,
          suggestions: mockAnalysisResult.suggestions,
        );
        
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            FeedbackScoreCard(
              analysisResult: testResult,
              showAnimation: false,
            ),
            theme: AppTheme.lightTheme,
          ),
        );

        expect(find.text(expectedLabel), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('shows detailed scores correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('80/100'), findsOneWidget); // Structure score
      expect(find.text('90/100'), findsOneWidget); // Clarity score
      expect(find.text('85/100'), findsOneWidget); // Fluency score
      
      // Check for progress indicators
      expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
    });

    testWidgets('displays additional metrics correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('Métricas Adicionales'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // Filler words count
      expect(find.text('2'), findsOneWidget); // Long pauses count
      expect(find.text('Muletillas'), findsOneWidget);
      expect(find.text('Pausas Largas'), findsOneWidget);
    });

    testWidgets('shows correct icons for each metric', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
      expect(find.byIcon(Icons.account_tree_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      expect(find.byIcon(Icons.waves_outlined), findsOneWidget);
      expect(find.byIcon(Icons.record_voice_over_outlined), findsOneWidget);
      expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);
    });

    testWidgets('handles animation correctly when enabled', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: true,
            animationDelay: const Duration(milliseconds: 100),
            animationDuration: const Duration(milliseconds: 500),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Initial state - should show 0 score during animation
      expect(find.text('0'), findsOneWidget);

      // Wait for animation to complete
      await tester.pump(const Duration(milliseconds: 100)); // Delay
      await tester.pump(const Duration(milliseconds: 500)); // Animation duration
      await tester.pump(const Duration(milliseconds: 800)); // Details delay
      await tester.pumpAndSettle();

      // Final state - should show actual score
      expect(find.text('85'), findsOneWidget);
    });

    testWidgets('applies correct theme colors', (WidgetTester tester) async {
      // Test light theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.byType(FeedbackScoreCard), findsOneWidget);

      // Test dark theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.darkTheme,
        ),
      );

      expect(find.byType(FeedbackScoreCard), findsOneWidget);
    });

    testWidgets('handles zero scores correctly', (WidgetTester tester) async {
      // Arrange
      final zeroScoreResult = AnalysisResult(
        overallScore: 0,
        structure: const ScoreDetail(score: 0, feedback: 'Poor structure'),
        clarity: const ScoreDetail(score: 0, feedback: 'Unclear'),
        fluency: const ScoreDetail(score: 0, feedback: 'Poor fluency'),
        fillerWords: mockAnalysisResult.fillerWords,
        pauses: mockAnalysisResult.pauses,
        suggestions: mockAnalysisResult.suggestions,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: zeroScoreResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('0'), findsOneWidget); // Overall score
      expect(find.text('0/100'), findsNWidgets(3)); // Detail scores
      expect(find.text('Requiere Práctica'), findsOneWidget);
    });

    testWidgets('handles maximum scores correctly', (WidgetTester tester) async {
      // Arrange
      final maxScoreResult = AnalysisResult(
        overallScore: 100,
        structure: const ScoreDetail(score: 100, feedback: 'Perfect structure'),
        clarity: const ScoreDetail(score: 100, feedback: 'Crystal clear'),
        fluency: const ScoreDetail(score: 100, feedback: 'Perfect fluency'),
        fillerWords: mockAnalysisResult.fillerWords,
        pauses: mockAnalysisResult.pauses,
        suggestions: mockAnalysisResult.suggestions,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: maxScoreResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('100'), findsOneWidget); // Overall score
      expect(find.text('100/100'), findsNWidgets(3)); // Detail scores
      expect(find.text('Excelente'), findsOneWidget);
    });

    testWidgets('maintains proper widget structure', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - check for proper widget hierarchy
      expect(find.byType(Card), findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(Row), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2)); // Background + progress
    });

    testWidgets('handles empty suggestions list', (WidgetTester tester) async {
      // Arrange
      final noSuggestionsResult = AnalysisResult(
        overallScore: mockAnalysisResult.overallScore,
        structure: mockAnalysisResult.structure,
        clarity: mockAnalysisResult.clarity,
        fluency: mockAnalysisResult.fluency,
        fillerWords: mockAnalysisResult.fillerWords,
        pauses: mockAnalysisResult.pauses,
        suggestions: const [],
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: noSuggestionsResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - widget should still render correctly
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.text('85'), findsOneWidget);
    });
  });
}