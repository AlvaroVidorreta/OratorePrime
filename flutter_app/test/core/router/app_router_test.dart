import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oratore/core/router/app_router.dart';
import 'package:oratore/core/theme/app_theme.dart';

void main() {
  group('AppRouter Tests', () {
    late GoRouter router;

    setUp(() {
      final container = ProviderContainer();
      router = container.read(appRouterProvider);
    });

    testWidgets('navigates to home route correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Assert - should be on home screen
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/'));
    });

    testWidgets('navigates to practice setup route', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to practice setup
      router.go('/practice-setup');
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/practice-setup'));
    });

    testWidgets('navigates to practice route with parameters', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to practice with parameters
      router.go('/practice', extra: {
        'mode': 'free',
        'duration': 5,
        'difficulty': 'moderate',
        'topic': 'Test Topic',
      });
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/practice'));
    });

    testWidgets('navigates to results route with session ID', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to results
      const sessionId = 'test-session-123';
      router.go('/results/$sessionId');
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/results/$sessionId'));
    });

    testWidgets('navigates to history route', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to history
      router.go('/history');
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/history'));
    });

    testWidgets('navigates to progress route', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to progress
      router.go('/progress');
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/progress'));
    });

    testWidgets('navigates to settings route', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to settings
      router.go('/settings');
      await tester.pumpAndSettle();

      // Assert
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/settings'));
    });

    testWidgets('shows error page for invalid routes', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to invalid route
      router.go('/invalid-route');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Page not found'), findsOneWidget);
      expect(find.text('Go Home'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('error page go home button works', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate to invalid route
      router.go('/invalid-route');
      await tester.pumpAndSettle();

      // Tap go home button
      await tester.tap(find.text('Go Home'));
      await tester.pumpAndSettle();

      // Assert - should be back on home
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/'));
    });

    group('Router Extension Methods', () {
      testWidgets('goToHome extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Navigate away first
        router.go('/settings');
        await tester.pumpAndSettle();

        // Use extension method
        router.goToHome();
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/'));
      });

      testWidgets('goToPracticeSetup extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        router.goToPracticeSetup();
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/practice-setup'));
      });

      testWidgets('goToPractice extension works with parameters', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        router.goToPractice(
          mode: 'free',
          duration: 5,
          difficulty: 'moderate',
          topic: 'Test Topic',
        );
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/practice'));
      });

      testWidgets('goToResults extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        const sessionId = 'test-session-456';
        router.goToResults(sessionId);
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/results/$sessionId'));
      });

      testWidgets('goToHistory extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        router.goToHistory();
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/history'));
      });

      testWidgets('goToProgress extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        router.goToProgress();
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/progress'));
      });

      testWidgets('goToSettings extension works', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme,
            ),
          ),
        );

        // Use extension method
        router.goToSettings();
        await tester.pumpAndSettle();

        // Assert
        expect(router.routerDelegate.currentConfiguration.uri.path, equals('/settings'));
      });
    });

    testWidgets('handles deep linking correctly', (WidgetTester tester) async {
      // Test direct navigation to deep route
      final deepLinkRouter = GoRouter(
        initialLocation: '/results/deep-link-session',
        routes: [
          GoRoute(
            path: '/results/:sessionId',
            name: 'results',
            builder: (context, state) {
              final sessionId = state.pathParameters['sessionId']!;
              return Scaffold(body: Text('Results: $sessionId'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: deepLinkRouter,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Assert
      expect(deepLinkRouter.routerDelegate.currentConfiguration.uri.path, 
             equals('/results/deep-link-session'));
    });

    testWidgets('maintains navigation state correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
          ),
        ),
      );

      // Navigate through multiple routes
      router.go('/practice-setup');
      await tester.pumpAndSettle();
      
      router.go('/history');
      await tester.pumpAndSettle();
      
      router.go('/settings');
      await tester.pumpAndSettle();

      // Assert final state
      expect(router.routerDelegate.currentConfiguration.uri.path, equals('/settings'));
    });
  });
}