import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oratore/shared/widgets/practice_mode_card.dart';
import 'package:oratore/shared/widgets/session_history_tile.dart';
import 'package:oratore/shared/models/practice_session.dart';
import 'package:oratore/shared/models/analysis_result.dart';
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('Navigation Integration Tests', () {
    late GoRouter testRouter;
    late PracticeSession mockSession;

    setUp(() {
      // Create a simple test router
      testRouter = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(
              body: Text('Home Screen'),
            ),
          ),
          GoRoute(
            path: '/practice-setup',
            builder: (context, state) => const Scaffold(
              body: Text('Practice Setup Screen'),
            ),
          ),
          GoRoute(
            path: '/results/:sessionId',
            builder: (context, state) {
              final sessionId = state.pathParameters['sessionId']!;
              return Scaffold(
                body: Text('Results Screen: $sessionId'),
              );
            },
          ),
        ],
      );

      mockSession = PracticeSession(
        id: 'test-session-1',
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Test Topic',
        transcript: 'Test transcript',
        feedback: AnalysisResult(
          overallScore: 85,
          structure: const ScoreDetail(score: 80, feedback: 'Good structure'),
          clarity: const ScoreDetail(score: 90, feedback: 'Very clear'),
          fluency: const ScoreDetail(score: 85, feedback: 'Good fluency'),
          fillerWords: const FillerWordsAnalysis(count: 3, examples: ['um', 'uh']),
          pauses: const PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.2),
          suggestions: const ['Practice more', 'Speak slower'],
        ),
        createdAt: DateTime.now(),
      );
    });

    testWidgets('practice mode card navigates correctly', (WidgetTester tester) async {
      bool navigationTriggered = false;
      String? navigatedRoute;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: testRouter,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Add a practice mode card to the home screen
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: PracticeModeCard(
                mode: PracticeMode.free,
                onTap: () {
                  navigationTriggered = true;
                  navigatedRoute = '/practice-setup';
                },
              ),
            ),
          ),
        ),
      );

      // Tap the practice mode card
      await tester.tap(find.byType(PracticeModeCard), warnIfMissed: false);
      await tester.pump();

      // Verify navigation was triggered
      expect(navigationTriggered, isTrue);
      expect(navigatedRoute, equals('/practice-setup'));
    });

    testWidgets('session history tile navigates to results', (WidgetTester tester) async {
      bool navigationTriggered = false;
      String? navigatedRoute;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SessionHistoryTile(
                session: mockSession,
                onTap: () {
                  navigationTriggered = true;
                  navigatedRoute = '/results/${mockSession.id}';
                },
              ),
            ),
          ),
        ),
      );

      // Tap the session history tile
      await tester.tap(find.byType(SessionHistoryTile), warnIfMissed: false);
      await tester.pump();

      // Verify navigation was triggered
      expect(navigationTriggered, isTrue);
      expect(navigatedRoute, equals('/results/test-session-1'));
    });

    testWidgets('widgets work together in navigation flow', (WidgetTester tester) async {
      final navigationHistory = <String>[];

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  PracticeModeCard(
                    mode: PracticeMode.free,
                    onTap: () => navigationHistory.add('practice-setup'),
                  ),
                  SessionHistoryTile(
                    session: mockSession,
                    onTap: () => navigationHistory.add('results'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Interact with both widgets
      await tester.tap(find.byType(PracticeModeCard), warnIfMissed: false);
      await tester.pump();

      await tester.tap(find.byType(SessionHistoryTile), warnIfMissed: false);
      await tester.pump();

      // Verify navigation history
      expect(navigationHistory, contains('practice-setup'));
      expect(navigationHistory, contains('results'));
      expect(navigationHistory.length, equals(2));
    });

    testWidgets('widgets maintain state during navigation', (WidgetTester tester) async {
      bool modeSelected = false;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: Column(
                    children: [
                      PracticeModeCard(
                        mode: PracticeMode.free,
                        isSelected: modeSelected,
                        onTap: () {
                          setState(() {
                            modeSelected = !modeSelected;
                          });
                        },
                      ),
                      if (modeSelected)
                        SessionHistoryTile(session: mockSession),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Initially, session tile should not be visible
      expect(find.byType(SessionHistoryTile), findsNothing);

      // Tap to select mode
      await tester.tap(find.byType(PracticeModeCard), warnIfMissed: false);
      await tester.pump();

      // Now session tile should be visible
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets handle theme changes correctly', (WidgetTester tester) async {
      bool isDarkTheme = false;

      await tester.pumpWidget(
        ProviderScope(
          child: StatefulBuilder(
            builder: (context, setState) {
              return MaterialApp(
                theme: isDarkTheme ? AppTheme.darkTheme : AppTheme.lightTheme,
                home: Scaffold(
                  appBar: AppBar(
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.brightness_6),
                        onPressed: () {
                          setState(() {
                            isDarkTheme = !isDarkTheme;
                          });
                        },
                      ),
                    ],
                  ),
                  body: Column(
                    children: [
                      PracticeModeCard(mode: PracticeMode.free),
                      SessionHistoryTile(session: mockSession),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      // Verify widgets render with light theme
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);

      // Switch to dark theme
      await tester.tap(find.byIcon(Icons.brightness_6));
      await tester.pump();

      // Verify widgets still render with dark theme
      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);
    });

    testWidgets('widgets handle responsive layout', (WidgetTester tester) async {
      // Test with small screen
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    PracticeModeCard(mode: PracticeMode.free),
                    SessionHistoryTile(session: mockSession),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);

      // Test with large screen
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Row(
                children: [
                  Expanded(child: PracticeModeCard(mode: PracticeMode.free)),
                  Expanded(child: SessionHistoryTile(session: mockSession)),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PracticeModeCard), findsOneWidget);
      expect(find.byType(SessionHistoryTile), findsOneWidget);

      // Reset to default
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });
  });
}