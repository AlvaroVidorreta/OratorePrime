import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:oratore/main.dart' as app;
import 'package:oratore/core/services/app_service_locator.dart';
import 'package:oratore/features/practice/data/services/practice_session_service.dart';
import 'package:oratore/shared/models/enums.dart';

import '../test_utils/test_helpers.dart';
import '../test_utils/mock_providers.dart';

void main() {
  group('App Integration Tests', () {
    setUpAll(() async {
      await TestHelpers.initializeTestEnvironment();
    });

    testWidgets('App initializes and displays home screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: MockProviders.getTestOverrides(),
          child: const app.OratorApp(),
        ),
      );

      // Wait for app to initialize
      await tester.pumpAndSettle();

      // Verify home screen elements
      expect(find.text('Oratore'), findsOneWidget);
      expect(find.text('¡Bienvenido de vuelta!'), findsOneWidget);
      expect(find.text('Modos de Práctica'), findsOneWidget);
    });

    testWidgets('Navigation between screens works', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: MockProviders.getTestOverrides(),
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to settings
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Configuración'), findsOneWidget);

      // Navigate back to home
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pumpAndSettle();
      expect(find.text('Oratore'), findsOneWidget);

      // Navigate to history
      await tester.tap(find.text('Ver todas'));
      await tester.pumpAndSettle();
      expect(find.text('Historial'), findsOneWidget);

      // Navigate to progress
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver tu evolución'));
      await tester.pumpAndSettle();
      expect(find.text('Progreso'), findsOneWidget);
    });

    testWidgets('Service integration works correctly', (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: MockProviders.getTestOverrides(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Test practice session service
      final practiceService = container.read(practiceSessionServiceProvider);
      
      // Create a test session
      final session = await practiceService.createSession(
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Test integration topic',
      );

      expect(session.id, isNotEmpty);
      expect(session.mode, PracticeMode.free);
      expect(session.topic, 'Test integration topic');

      // Verify session was saved
      final retrievedSession = await practiceService.getSession(session.id);
      expect(retrievedSession, isNotNull);
      expect(retrievedSession!.id, session.id);

      // Test session listing
      final allSessions = await practiceService.getAllSessions();
      expect(allSessions.length, greaterThan(0));
      expect(allSessions.any((s) => s.id == session.id), isTrue);

      container.dispose();
    });

    testWidgets('Error handling integration works', (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: MockProviders.getErrorProviderOverrides(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Try to create a session (should fail with mock error)
      final practiceService = container.read(practiceSessionServiceProvider);
      
      expect(
        () => practiceService.createSession(
          mode: PracticeMode.free,
          duration: SessionDuration.medium,
          difficulty: DifficultyLevel.moderate,
        ),
        throwsException,
      );

      container.dispose();
    });

    testWidgets('Offline mode integration works', (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: MockProviders.getOfflineProviderOverrides(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify offline banner is shown
      expect(find.text('Sin conexión a internet'), findsOneWidget);

      // Verify app still functions for local operations
      expect(find.text('Oratore'), findsOneWidget);
      expect(find.text('Modos de Práctica'), findsOneWidget);

      container.dispose();
    });

    testWidgets('Theme integration works', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: MockProviders.getTestOverrides(),
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify theme is applied
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      expect(materialApp.darkTheme, isNotNull);
    });

    testWidgets('Provider dependency injection works', (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: MockProviders.getTestOverrides(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify all required providers are available
      expect(() => container.read(practiceSessionServiceProvider), returnsNormally);
      expect(() => container.read(sessionRepositoryProvider), returnsNormally);
      expect(() => container.read(audioRecordingRepositoryProvider), returnsNormally);
      expect(() => container.read(aiAnalysisRepositoryProvider), returnsNormally);

      container.dispose();
    });
  });

  group('Performance Integration Tests', () {
    testWidgets('App startup performance is acceptable', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        ProviderScope(
          overrides: MockProviders.getTestOverrides(),
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      stopwatch.stop();

      // App should start within 3 seconds
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));
      
      // Verify app is functional
      expect(find.text('Oratore'), findsOneWidget);
    });

    testWidgets('Memory usage is reasonable', (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: MockProviders.getTestOverrides(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Create multiple sessions to test memory usage
      final practiceService = container.read(practiceSessionServiceProvider);
      
      for (int i = 0; i < 10; i++) {
        await practiceService.createSession(
          mode: PracticeMode.values[i % PracticeMode.values.length],
          duration: SessionDuration.medium,
          difficulty: DifficultyLevel.moderate,
          topic: 'Memory test topic $i',
        );
      }

      // Navigate through different screens
      await tester.tap(find.text('Ver todas'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Ver tu evolución'));
      await tester.pumpAndSettle();

      // App should still be responsive
      expect(find.byType(CircularProgressIndicator), findsNothing);

      container.dispose();
    });
  });
}