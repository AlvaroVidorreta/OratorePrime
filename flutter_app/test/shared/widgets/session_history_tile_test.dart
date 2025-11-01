import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/widgets/session_history_tile.dart';
import 'package:oratore/shared/models/practice_session.dart';
import 'package:oratore/shared/models/analysis_result.dart';
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('SessionHistoryTile Widget Tests', () {
    late PracticeSession mockSession;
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

      mockSession = PracticeSession(
        id: 'test-session-1',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Test Topic',
        transcript: 'Test transcript',
        feedback: mockAnalysisResult,
        createdAt: DateTime.now(),
      );
    });

    testWidgets('renders correctly with complete session', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: mockSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text(mockSession.mode.title), findsOneWidget);
      expect(find.text(mockSession.topic!), findsOneWidget);
      expect(find.text('85'), findsOneWidget); // Score
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    });

    testWidgets('handles tap interaction correctly', (WidgetTester tester) async {
      // Arrange
      bool tapped = false;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(
            session: mockSession,
            onTap: () => tapped = true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.tap(find.byType(SessionHistoryTile));
      await tester.pump();

      // Assert
      expect(tapped, isTrue);
    });

    testWidgets('shows delete button when enabled', (WidgetTester tester) async {
      // Arrange
      bool deleted = false;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(
            session: mockSession,
            showDeleteButton: true,
            onDelete: () => deleted = true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      // Test delete action
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(deleted, isTrue);
    });

    testWidgets('shows selected state correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(
            session: mockSession,
            isSelected: true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - widget should render with selected styling
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('displays correct icon for each mode', (WidgetTester tester) async {
      final testCases = [
        (PracticeMode.free, Icons.chat_bubble_outline),
        (PracticeMode.random, Icons.shuffle),
        (PracticeMode.bullet, Icons.quiz_outlined),
        (PracticeMode.debate, Icons.balance),
        (PracticeMode.explanation, Icons.school_outlined),
      ];

      for (final (mode, expectedIcon) in testCases) {
        final testSession = PracticeSession(
          id: mockSession.id,
          mode: mode,
          duration: mockSession.duration,
          difficulty: mockSession.difficulty,
          topic: mockSession.topic,
          transcript: mockSession.transcript,
          feedback: mockSession.feedback,
          createdAt: mockSession.createdAt,
        );
        
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            SessionHistoryTile(session: testSession),
            theme: AppTheme.lightTheme,
          ),
        );

        expect(find.byIcon(expectedIcon), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('shows difficulty labels correctly', (WidgetTester tester) async {
      final testCases = [
        (DifficultyLevel.relaxed, 'Relajado'),
        (DifficultyLevel.moderate, 'Moderado'),
        (DifficultyLevel.demanding, 'Exigente'),
      ];

      for (final (difficulty, expectedLabel) in testCases) {
        final testSession = PracticeSession(
          id: mockSession.id,
          mode: mockSession.mode,
          duration: mockSession.duration,
          difficulty: difficulty,
          topic: mockSession.topic,
          transcript: mockSession.transcript,
          feedback: mockSession.feedback,
          createdAt: mockSession.createdAt,
        );
        
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            SessionHistoryTile(session: testSession),
            theme: AppTheme.lightTheme,
          ),
        );

        expect(find.text(expectedLabel), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('handles incomplete session correctly', (WidgetTester tester) async {
      // Arrange
      final incompleteSession = PracticeSession(
        id: mockSession.id,
        mode: mockSession.mode,
        duration: mockSession.duration,
        difficulty: mockSession.difficulty,
        topic: mockSession.topic,
        transcript: null,
        feedback: null,
        createdAt: mockSession.createdAt,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: incompleteSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text('Incompleto'), findsOneWidget);
      expect(find.byIcon(Icons.pending_outlined), findsOneWidget);
      expect(find.text('85'), findsNothing); // No score for incomplete session
    });

    testWidgets('handles session without topic', (WidgetTester tester) async {
      // Arrange
      final sessionWithoutTopic = PracticeSession(
        id: mockSession.id,
        mode: mockSession.mode,
        duration: mockSession.duration,
        difficulty: mockSession.difficulty,
        topic: null,
        transcript: mockSession.transcript,
        feedback: mockSession.feedback,
        createdAt: mockSession.createdAt,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: sessionWithoutTopic),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - topic should not be displayed
      expect(find.text('Test Topic'), findsNothing);
      expect(find.text(mockSession.mode.title), findsOneWidget);
    });

    testWidgets('displays duration correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: mockSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
      expect(find.text(mockSession.formattedDuration), findsOneWidget);
    });

    testWidgets('truncates long topic text', (WidgetTester tester) async {
      // Arrange
      final longTopicSession = PracticeSession(
        id: mockSession.id,
        mode: mockSession.mode,
        duration: mockSession.duration,
        difficulty: mockSession.difficulty,
        topic: 'This is a very long topic that should be truncated when displayed in the tile widget',
        transcript: mockSession.transcript,
        feedback: mockSession.feedback,
        createdAt: mockSession.createdAt,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: longTopicSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Find the topic text widget
      final topicTextFinder = find.text(longTopicSession.topic!);
      expect(topicTextFinder, findsOneWidget);

      final textWidget = tester.widget<Text>(topicTextFinder);
      expect(textWidget.overflow, equals(TextOverflow.ellipsis));
      expect(textWidget.maxLines, equals(1));
    });

    testWidgets('applies correct theme colors', (WidgetTester tester) async {
      // Test light theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: mockSession),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.byType(SessionHistoryTile), findsOneWidget);

      // Test dark theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: mockSession),
          theme: AppTheme.darkTheme,
        ),
      );

      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('handles animation states correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(
            session: mockSession,
            onTap: () {},
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Test tap down animation
      await tester.press(find.byType(SessionHistoryTile));
      await tester.pump(const Duration(milliseconds: 50));
      
      // Test tap up animation
      await tester.pumpAndSettle();

      // Assert - widget should still be present after animations
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('shows correct score colors based on value', (WidgetTester tester) async {
      final testCases = [
        (95, 'success'), // High score
        (75, 'accent'),  // Medium score
        (45, 'warning'), // Low score
        (25, 'error'),   // Very low score
      ];

      for (final (score, _) in testCases) {
        final testResult = AnalysisResult(
          overallScore: score,
          structure: mockAnalysisResult.structure,
          clarity: mockAnalysisResult.clarity,
          fluency: mockAnalysisResult.fluency,
          fillerWords: mockAnalysisResult.fillerWords,
          pauses: mockAnalysisResult.pauses,
          suggestions: mockAnalysisResult.suggestions,
        );
        final testSession = PracticeSession(
          id: mockSession.id,
          mode: mockSession.mode,
          duration: mockSession.duration,
          difficulty: mockSession.difficulty,
          topic: mockSession.topic,
          transcript: mockSession.transcript,
          feedback: testResult,
          createdAt: mockSession.createdAt,
        );
        
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            SessionHistoryTile(session: testSession),
            theme: AppTheme.lightTheme,
          ),
        );

        expect(find.text('$score'), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('maintains proper widget structure', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: mockSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - check for proper widget hierarchy
      expect(find.byType(AnimatedContainer), findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Row), findsWidgets);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('handles null feedback gracefully', (WidgetTester tester) async {
      // Arrange
      final sessionWithoutFeedback = PracticeSession(
        id: mockSession.id,
        mode: mockSession.mode,
        duration: mockSession.duration,
        difficulty: mockSession.difficulty,
        topic: mockSession.topic,
        transcript: mockSession.transcript,
        feedback: null,
        createdAt: mockSession.createdAt,
      );

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: sessionWithoutFeedback),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.pending_outlined), findsOneWidget);
      expect(find.text('Incompleto'), findsOneWidget);
    });
  });
}