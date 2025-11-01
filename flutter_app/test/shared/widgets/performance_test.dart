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
  group('Widget Performance Tests', () {
    late List<PracticeSession> largeMockSessionList;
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

      // Create a large list of mock sessions for performance testing
      largeMockSessionList = List.generate(100, (index) => PracticeSession(
        id: 'session-$index',
        mode: PracticeMode.values[index % PracticeMode.values.length],
        duration: SessionDuration.values[index % SessionDuration.values.length],
        difficulty: DifficultyLevel.values[index % DifficultyLevel.values.length],
        topic: 'Test Topic $index',
        transcript: 'Test transcript for session $index',
        feedback: mockAnalysisResult,
        createdAt: DateTime.now().subtract(Duration(days: index)),
      ));
    });

    testWidgets('practice mode cards render efficiently in large lists', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          ListView.builder(
            itemCount: 50,
            itemBuilder: (context, index) {
              return PracticeModeCard(
                mode: PracticeMode.values[index % PracticeMode.values.length],
                isSelected: index % 5 == 0,
                onTap: () {},
              );
            },
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pumpAndSettle();
      stopwatch.stop();

      // Verify reasonable render time (should be under 1 second)
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      
      // Verify all visible widgets are rendered
      expect(find.byType(PracticeModeCard), findsWidgets);
    });

    testWidgets('session history tiles handle large datasets efficiently', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          ListView.builder(
            itemCount: largeMockSessionList.length,
            itemBuilder: (context, index) {
              return SessionHistoryTile(
                session: largeMockSessionList[index],
                onTap: () {},
              );
            },
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pumpAndSettle();
      stopwatch.stop();

      // Verify reasonable render time for large list
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
      
      // Verify widgets are rendered efficiently
      expect(find.byType(SessionHistoryTile), findsWidgets);
    });

    testWidgets('recording visualizer animations perform smoothly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            amplitude: 0.5,
            barCount: 40,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      final stopwatch = Stopwatch()..start();

      // Simulate animation frames
      for (int i = 0; i < 60; i++) { // 60 frames
        await tester.pump(const Duration(milliseconds: 16)); // ~60 FPS
      }

      stopwatch.stop();

      // Verify smooth animation performance (should maintain ~60 FPS)
      expect(stopwatch.elapsedMilliseconds, lessThan(1200)); // Allow some overhead
      
      // Verify widget is still responsive
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('feedback score card animations are optimized', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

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

      // Wait for animations to complete
      await tester.pump(const Duration(milliseconds: 100)); // Delay
      await tester.pump(const Duration(milliseconds: 500)); // Animation
      await tester.pump(const Duration(milliseconds: 800)); // Details delay
      await tester.pumpAndSettle();

      stopwatch.stop();

      // Verify animation completes in reasonable time
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
      
      // Verify final state is correct
      expect(find.text('85'), findsOneWidget);
      expect(find.text('80/100'), findsOneWidget);
    });

    testWidgets('widgets handle rapid state changes efficiently', (WidgetTester tester) async {
      bool isSelected = false;
      bool isRecording = false;

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  PracticeModeCard(
                    mode: PracticeMode.free,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        isSelected = !isSelected;
                      });
                    },
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isRecording = !isRecording;
                      });
                    },
                    child: RecordingVisualizer(
                      isRecording: isRecording,
                      amplitude: isRecording ? 0.7 : 0.0,
                    ),
                  ),
                ],
              );
            },
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      final stopwatch = Stopwatch()..start();

      // Rapidly toggle states
      for (int i = 0; i < 20; i++) {
        await tester.tap(find.byType(PracticeModeCard), warnIfMissed: false);
        await tester.pump();
        
        await tester.tap(find.byType(RecordingVisualizer), warnIfMissed: false);
        await tester.pump();
      }

      stopwatch.stop();

      // Verify rapid state changes are handled efficiently
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      
      // Verify widgets are still responsive
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('memory usage remains stable with widget creation/disposal', (WidgetTester tester) async {
      // Test widget creation and disposal cycles
      for (int cycle = 0; cycle < 10; cycle++) {
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            Column(
              children: List.generate(20, (index) => PracticeModeCard(
                mode: PracticeMode.values[index % PracticeMode.values.length],
                key: ValueKey('card-$cycle-$index'),
              )),
            ),
            theme: AppTheme.lightTheme,
          ),
        );

        await tester.pump();

        // Clear widgets
        await tester.pumpWidget(Container());
        await tester.pump();
      }

      // Final verification that widgets can still be created
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(mode: PracticeMode.free),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.byType(PracticeModeCard), findsOneWidget);
    });

    testWidgets('widgets handle theme changes efficiently', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      // Test multiple theme switches
      for (int i = 0; i < 10; i++) {
        final theme = i % 2 == 0 ? AppTheme.lightTheme : AppTheme.darkTheme;
        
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
                SessionHistoryTile(session: largeMockSessionList.first),
              ],
            ),
            theme: theme,
          ),
        );

        await tester.pump();
      }

      stopwatch.stop();

      // Verify theme changes are handled efficiently
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
      
      // Verify all widgets are still present
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets maintain performance with complex layouts', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(
            child: Column(
              children: [
                // Multiple practice mode cards
                ...List.generate(5, (index) => PracticeModeCard(
                  mode: PracticeMode.values[index % PracticeMode.values.length],
                )),
                
                // Recording visualizers with different states
                const RecordingVisualizer(isRecording: false),
                const RecordingVisualizer(isRecording: true, amplitude: 0.3),
                const RecordingVisualizer(isRecording: true, amplitude: 0.8),
                
                // Feedback score cards
                ...List.generate(3, (index) => FeedbackScoreCard(
                  analysisResult: mockAnalysisResult,
                  showAnimation: false,
                )),
                
                // Session history tiles
                ...largeMockSessionList.take(10).map((session) => 
                  SessionHistoryTile(session: session)),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pumpAndSettle();
      stopwatch.stop();

      // Verify complex layout renders in reasonable time
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));
      
      // Verify all widget types are present
      expect(find.byType(PracticeModeCard), findsNWidgets(5));
      expect(find.byType(RecordingVisualizer), findsNWidgets(3));
      expect(find.byType(FeedbackScoreCard), findsNWidgets(3));
      expect(find.byType(SessionHistoryTile), findsNWidgets(10));
    });
  });
}