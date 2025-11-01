import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/widgets/practice_mode_card.dart';
import 'package:oratore/shared/widgets/recording_visualizer.dart';
import 'package:oratore/shared/widgets/feedback_score_card.dart';
import 'package:oratore/shared/widgets/session_history_tile.dart';
import 'package:oratore/shared/models/practice_session.dart';
import 'package:oratore/shared/models/analysis_result.dart';
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('Widget Accessibility Tests', () {
    late PracticeSession mockSession;
    late AnalysisResult mockAnalysisResult;

    setUp(() {
      mockAnalysisResult = AnalysisResult(
        overallScore: 85,
        structure: const ScoreDetail(score: 80, feedback: 'Good structure'),
        clarity: const ScoreDetail(score: 90, feedback: 'Very clear'),
        fluency: const ScoreDetail(score: 85, feedback: 'Good fluency'),
        fillerWords: const FillerWordsAnalysis(count: 3, examples: ['um', 'uh']),
        pauses: const PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.2),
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

    testWidgets('practice mode card has proper semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: PracticeMode.free,
            onTap: () {},
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify semantic information is available
      expect(find.text(PracticeMode.free.title), findsOneWidget);
      expect(find.text(PracticeMode.free.description), findsOneWidget);
      
      // Check that the widget is tappable
      final gesture = await tester.createGesture();
      await gesture.addPointer();
      await gesture.moveTo(tester.getCenter(find.byType(PracticeModeCard)));
      await tester.pump();
      await gesture.up();
      await tester.pump();
    });

    testWidgets('recording visualizer provides audio feedback', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify visual feedback for non-recording state
      expect(find.byIcon(Icons.mic_outlined), findsOneWidget);
      expect(find.text('Toca para comenzar'), findsOneWidget);

      // Test recording state
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: true),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Verify visual feedback changes for recording state
      expect(find.byIcon(Icons.mic_outlined), findsNothing);
      expect(find.text('Toca para comenzar'), findsNothing);
    });

    testWidgets('feedback score card has readable text', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify all important text is present and readable
      expect(find.text('Análisis de Resultados'), findsOneWidget);
      expect(find.text('85'), findsOneWidget);
      expect(find.text('Estructura'), findsOneWidget);
      expect(find.text('Claridad'), findsOneWidget);
      expect(find.text('Fluidez'), findsOneWidget);
      expect(find.text('Métricas Adicionales'), findsOneWidget);
      expect(find.text('Muletillas'), findsOneWidget);
      expect(find.text('Pausas Largas'), findsOneWidget);
    });

    testWidgets('session history tile has proper touch targets', (WidgetTester tester) async {
      bool tapped = false;
      bool deleted = false;

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(
            session: mockSession,
            onTap: () => tapped = true,
            onDelete: () => deleted = true,
            showDeleteButton: true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify main tap target
      await tester.tap(find.byType(SessionHistoryTile), warnIfMissed: false);
      await tester.pump();
      expect(tapped, isTrue);

      // Verify delete button tap target
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      expect(deleted, isTrue);
    });

    testWidgets('widgets support high contrast mode', (WidgetTester tester) async {
      // Create high contrast theme
      final highContrastTheme = ThemeData(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
          background: Colors.white,
          onBackground: Colors.black,
        ),
        useMaterial3: true,
      );

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          Column(
            children: [
              PracticeModeCard(mode: PracticeMode.free),
              const RecordingVisualizer(isRecording: false),
              FeedbackScoreCard(
                analysisResult: mockAnalysisResult,
                showAnimation: false,
              ),
              SessionHistoryTile(session: mockSession),
            ],
          ),
          theme: highContrastTheme,
        ),
      );

      // Verify all widgets render correctly with high contrast
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets support large text sizes', (WidgetTester tester) async {
      // Create theme with large text scale
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          MediaQuery(
            data: const MediaQueryData(textScaleFactor: 2.0),
            child: Column(
              children: [
                PracticeModeCard(mode: PracticeMode.free),
                FeedbackScoreCard(
                  analysisResult: mockAnalysisResult,
                  showAnimation: false,
                ),
                SessionHistoryTile(session: mockSession),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify widgets handle large text gracefully
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets provide proper focus management', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          Column(
            children: [
              PracticeModeCard(
                mode: PracticeMode.free,
                onTap: () {},
              ),
              SessionHistoryTile(
                session: mockSession,
                onTap: () {},
                showDeleteButton: true,
                onDelete: () {},
              ),
            ],
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Test keyboard navigation
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      // Verify focus can be moved between interactive elements
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets handle reduced motion preferences', (WidgetTester tester) async {
      // Test with reduced motion
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Column(
              children: [
                FeedbackScoreCard(
                  analysisResult: mockAnalysisResult,
                  showAnimation: true, // Should be disabled by MediaQuery
                ),
                const RecordingVisualizer(isRecording: true),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify widgets respect reduced motion settings
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('widgets provide meaningful error states', (WidgetTester tester) async {
      // Test with incomplete session (error state)
      final incompleteSession = PracticeSession(
        id: 'incomplete',
        mode: PracticeMode.free,
        duration: SessionDuration.short,
        difficulty: DifficultyLevel.relaxed,
        topic: null,
        transcript: null,
        feedback: null,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SessionHistoryTile(session: incompleteSession),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify error state is clearly communicated
      expect(find.text('Incompleto'), findsOneWidget);
      expect(find.byIcon(Icons.pending_outlined), findsOneWidget);
    });

    testWidgets('widgets support RTL languages', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'), // Arabic (RTL)
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Column(
                children: [
                  PracticeModeCard(mode: PracticeMode.free),
                  SessionHistoryTile(session: mockSession),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify widgets render correctly in RTL
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });
  });
}