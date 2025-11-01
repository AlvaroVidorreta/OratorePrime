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
  group('Widgets Integration Tests', () {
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

    testWidgets('all widgets render together correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(
            child: Column(
              children: [
                const PracticeModeCard(mode: PracticeMode.free),
                const SizedBox(height: 16),
                const RecordingVisualizer(isRecording: false),
                const SizedBox(height: 16),
                FeedbackScoreCard(
                  analysisResult: mockAnalysisResult,
                  showAnimation: false,
                ),
                const SizedBox(height: 16),
                SessionHistoryTile(session: mockSession),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - all widgets should be present
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets work together in practice flow simulation', (WidgetTester tester) async {
      bool modeSelected = false;
      bool recordingStarted = false;

      // Simulate practice flow
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  // Mode selection
                  PracticeModeCard(
                    mode: PracticeMode.free,
                    isSelected: modeSelected,
                    onTap: () {
                      setState(() {
                        modeSelected = true;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Recording visualizer
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        recordingStarted = !recordingStarted;
                      });
                    },
                    child: RecordingVisualizer(
                      isRecording: recordingStarted,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Results (shown after recording)
                  if (recordingStarted) ...[
                    FeedbackScoreCard(
                      analysisResult: mockAnalysisResult,
                      showAnimation: false,
                    ),
                    const SizedBox(height: 16),
                    SessionHistoryTile(session: mockSession),
                  ],
                ],
              );
            },
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Step 1: Select mode
      await tester.tap(find.byType(PracticeModeCard));
      await tester.pump();
      expect(modeSelected, isTrue);

      // Step 2: Start recording
      await tester.tap(find.byType(RecordingVisualizer));
      await tester.pump();
      expect(recordingStarted, isTrue);

      // Step 3: Verify results are shown
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets maintain consistent styling across themes', (WidgetTester tester) async {
      final widgetTree = Column(
        children: [
          const PracticeModeCard(mode: PracticeMode.free, isSelected: true),
          const RecordingVisualizer(isRecording: true),
          FeedbackScoreCard(
            analysisResult: mockAnalysisResult,
            showAnimation: false,
          ),
          SessionHistoryTile(session: mockSession),
        ],
      );

      // Test light theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(child: widgetTree),
          theme: AppTheme.lightTheme,
        ),
      );

      // Allow animations to settle
      await tester.pump(const Duration(milliseconds: 100));

      // Verify all widgets render in light theme
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);

      // Test dark theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(child: widgetTree),
          theme: AppTheme.darkTheme,
        ),
      );

      // Allow animations to settle
      await tester.pump(const Duration(milliseconds: 100));

      // Verify all widgets render in dark theme
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets handle state changes correctly together', (WidgetTester tester) async {
      // Test state management across multiple widgets
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  // Multiple mode cards with different states
                  ...PracticeMode.values.map((mode) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: PracticeModeCard(
                      mode: mode,
                      isSelected: mode == PracticeMode.free,
                    ),
                  )),
                  
                  // Recording visualizer with different states
                  const RecordingVisualizer(isRecording: false),
                  const RecordingVisualizer(isRecording: true, amplitude: 0.5),
                  
                  // Multiple session tiles
                  ...List.generate(3, (index) => SessionHistoryTile(
                    session: PracticeSession(
                      id: 'session-$index',
                      mode: PracticeMode.values[index % PracticeMode.values.length],
                      duration: mockSession.duration,
                      difficulty: mockSession.difficulty,
                      topic: mockSession.topic,
                      transcript: mockSession.transcript,
                      feedback: mockSession.feedback,
                      createdAt: mockSession.createdAt,
                    ),
                  )),
                ],
              );
            },
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Allow all animations to settle
      await tester.pump(const Duration(milliseconds: 200));

      // Verify all widgets are rendered
      expect(find.byType(PracticeModeCard), findsNWidgets(PracticeMode.values.length));
      expect(find.byType(RecordingVisualizer), findsNWidgets(2));
      expect(find.byType(SessionHistoryTile), findsNWidgets(3));
    });

    testWidgets('widgets handle user interactions correctly in sequence', (WidgetTester tester) async {
      final interactions = <String>[];

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          Column(
            children: [
              PracticeModeCard(
                mode: PracticeMode.free,
                onTap: () => interactions.add('mode_selected'),
              ),
              SessionHistoryTile(
                session: mockSession,
                onTap: () => interactions.add('session_tapped'),
                onDelete: () => interactions.add('session_deleted'),
                showDeleteButton: true,
              ),
            ],
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Interact with mode card
      await tester.tap(find.byType(PracticeModeCard));
      await tester.pump();

      // Interact with session tile
      await tester.tap(find.byType(SessionHistoryTile));
      await tester.pump();

      // Interact with delete button
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      // Verify interactions were recorded
      expect(interactions, contains('mode_selected'));
      expect(interactions, contains('session_tapped'));
      expect(interactions, contains('session_deleted'));
    });

    testWidgets('widgets handle edge cases gracefully together', (WidgetTester tester) async {
      // Test with edge case data
      final edgeCaseSession = PracticeSession(
        id: '',
        mode: PracticeMode.free,
        duration: SessionDuration.short,
        difficulty: DifficultyLevel.relaxed,
        topic: null,
        transcript: null,
        feedback: null,
        createdAt: DateTime.now(),
      );

      final edgeCaseResult = AnalysisResult(
        overallScore: 0,
        structure: const ScoreDetail(score: 0, feedback: ''),
        clarity: const ScoreDetail(score: 0, feedback: ''),
        fluency: const ScoreDetail(score: 0, feedback: ''),
        fillerWords: const FillerWordsAnalysis(
          count: 0,
          examples: [],
        ),
        pauses: const PauseAnalysis(
          longPausesCount: 0,
          averageGapSeconds: 0.0,
        ),
        suggestions: const [],
      );

      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(
            child: Column(
              children: [
                const PracticeModeCard(mode: PracticeMode.free, isEnabled: false),
                const RecordingVisualizer(isRecording: false, amplitude: 0.0),
                FeedbackScoreCard(
                  analysisResult: edgeCaseResult,
                  showAnimation: false,
                ),
                SessionHistoryTile(session: edgeCaseSession),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Verify widgets handle edge cases gracefully
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets maintain performance with multiple instances', (WidgetTester tester) async {
      // Test performance with many widget instances
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          SingleChildScrollView(
            child: Column(
              children: [
                // Multiple mode cards
                ...List.generate(10, (index) => PracticeModeCard(
                  mode: PracticeMode.values[index % PracticeMode.values.length],
                )),
                
                // Multiple visualizers
                ...List.generate(5, (index) => RecordingVisualizer(
                  isRecording: index % 2 == 0,
                  amplitude: index * 0.2,
                )),
                
                // Multiple session tiles
                ...List.generate(20, (index) => SessionHistoryTile(
                  session: PracticeSession(
                    id: 'session-$index',
                    mode: mockSession.mode,
                    duration: mockSession.duration,
                    difficulty: mockSession.difficulty,
                    topic: mockSession.topic,
                    transcript: mockSession.transcript,
                    feedback: mockSession.feedback,
                    createdAt: mockSession.createdAt,
                  ),
                )),
              ],
            ),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Allow all widgets to render
      await tester.pump(const Duration(milliseconds: 100));

      // Verify all widgets are present
      expect(find.byType(PracticeModeCard), findsNWidgets(10));
      expect(find.byType(RecordingVisualizer), findsNWidgets(5));
      expect(find.byType(SessionHistoryTile), findsNWidgets(20));
    });
  });
}