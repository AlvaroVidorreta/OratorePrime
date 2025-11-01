import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';

import 'package:oratore/main.dart' as app;
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/features/practice/data/services/practice_session_service.dart';
import 'package:oratore/core/services/app_service_locator.dart';

import '../test_utils/test_helpers.dart';
import '../test_utils/mock_providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Practice Flow Integration Tests', () {
    late ProviderContainer container;

    setUpAll(() async {
      // Initialize test environment
      await TestHelpers.initializeTestEnvironment();
    });

    setUp(() {
      container = ProviderContainer(
        overrides: MockProviders.getTestOverrides(),
      );
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('Complete practice session flow', (WidgetTester tester) async {
      // Start the app
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify home screen is displayed
      expect(find.text('Oratore'), findsOneWidget);
      expect(find.text('Modos de Práctica'), findsOneWidget);

      // Navigate to practice setup
      await tester.tap(find.text('Comenzar Práctica').first);
      await tester.pumpAndSettle();

      // Verify practice setup screen
      expect(find.text('Configurar Práctica'), findsOneWidget);

      // Select practice mode (Free Speech)
      await tester.tap(find.byType(PracticeModeCard).first);
      await tester.pumpAndSettle();

      // Select duration (5 minutes)
      await tester.tap(find.text('5 min'));
      await tester.pumpAndSettle();

      // Select difficulty (Moderate)
      await tester.tap(find.text('Moderado'));
      await tester.pumpAndSettle();

      // Enter topic for free speech
      await tester.enterText(
        find.byType(TextField),
        'La importancia de la comunicación efectiva',
      );
      await tester.pumpAndSettle();

      // Start practice session
      await tester.tap(find.text('Comenzar Práctica'));
      await tester.pumpAndSettle();

      // Verify practice recording screen
      expect(find.text('Práctica'), findsOneWidget);
      expect(find.text('¿Listo para practicar?'), findsOneWidget);

      // Start recording
      await tester.tap(find.text('Comenzar Grabación'));
      await tester.pumpAndSettle();

      // Verify recording state
      expect(find.text('Grabando'), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);

      // Wait for a short recording period
      await tester.pump(const Duration(seconds: 2));

      // Stop recording
      await tester.tap(find.text('Finalizar'));
      await tester.pumpAndSettle();

      // Verify processing state
      expect(find.text('Procesando...'), findsOneWidget);

      // Wait for processing to complete (mocked)
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Verify navigation to results screen
      expect(find.text('Resultados'), findsOneWidget);
      expect(find.byType(FeedbackScoreCard), findsOneWidget);

      // Verify session was saved
      final practiceService = container.read(practiceSessionServiceProvider);
      final sessions = await practiceService.getAllSessions();
      expect(sessions.length, greaterThan(0));

      // Verify session data
      final session = sessions.first;
      expect(session.mode, PracticeMode.free);
      expect(session.topic, 'La importancia de la comunicación efectiva');
      expect(session.isCompleted, isTrue);
    });

    testWidgets('Practice session with error handling', (WidgetTester tester) async {
      // Override providers to simulate errors
      final errorContainer = ProviderContainer(
        overrides: [
          ...MockProviders.getTestOverrides(),
          MockProviders.getErrorProviderOverrides(),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: errorContainer,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to practice setup
      await tester.tap(find.text('Comenzar Práctica').first);
      await tester.pumpAndSettle();

      // Configure practice session
      await tester.tap(find.byType(PracticeModeCard).first);
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('3 min'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Relajado'));
      await tester.pumpAndSettle();

      // Try to start practice (should fail)
      await tester.tap(find.text('Comenzar Práctica'));
      await tester.pumpAndSettle();

      // Verify error handling
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);

      errorContainer.dispose();
    });

    testWidgets('Practice session persistence across app lifecycle', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Start a practice session
      await _startPracticeSession(tester);

      // Simulate app going to background
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/lifecycle',
        (message) async => null,
      );

      // Simulate app lifecycle change to paused
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/lifecycle',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('AppLifecycleState.paused'),
        ),
        (data) {},
      );
      await tester.pumpAndSettle();

      // Simulate app resuming
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/lifecycle',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('AppLifecycleState.resumed'),
        ),
        (data) {},
      );
      await tester.pumpAndSettle();

      // Verify session state is restored
      expect(find.text('Grabando'), findsOneWidget);
    });

    testWidgets('Offline mode handling', (WidgetTester tester) async {
      // Override connectivity to simulate offline mode
      final offlineContainer = ProviderContainer(
        overrides: [
          ...MockProviders.getTestOverrides(),
          MockProviders.getOfflineProviderOverrides(),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: offlineContainer,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify offline banner is shown
      expect(find.text('Sin conexión a internet'), findsOneWidget);

      // Try to start practice session (should work offline for recording)
      await _startPracticeSession(tester);

      // Verify recording works offline
      expect(find.text('Grabando'), findsOneWidget);

      // Stop recording
      await tester.tap(find.text('Finalizar'));
      await tester.pumpAndSettle();

      // Verify appropriate offline message for AI analysis
      expect(find.text('Sin conexión'), findsOneWidget);

      offlineContainer.dispose();
    });

    testWidgets('Memory pressure handling', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Start multiple practice sessions to simulate memory pressure
      for (int i = 0; i < 3; i++) {
        await _startPracticeSession(tester);
        await tester.tap(find.text('Finalizar'));
        await tester.pumpAndSettle();
        
        // Navigate back to home
        await tester.tap(find.byIcon(Icons.arrow_back_ios));
        await tester.pumpAndSettle();
      }

      // Verify app handles memory pressure gracefully
      expect(find.text('Oratore'), findsOneWidget);
    });
  });

  group('Data Persistence Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: MockProviders.getTestOverrides(),
      );
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('Session data persistence', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Create multiple sessions
      final practiceService = container.read(practiceSessionServiceProvider);
      
      for (int i = 0; i < 5; i++) {
        await practiceService.createSession(
          mode: PracticeMode.values[i % PracticeMode.values.length],
          duration: SessionDuration.medium,
          difficulty: DifficultyLevel.moderate,
          topic: 'Test topic $i',
        );
      }

      // Navigate to history screen
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();

      // Verify sessions are displayed
      expect(find.byType(SessionHistoryTile), findsNWidgets(5));

      // Test session deletion
      await tester.longPress(find.byType(SessionHistoryTile).first);
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();

      // Verify session was deleted
      expect(find.byType(SessionHistoryTile), findsNWidgets(4));
    });

    testWidgets('User preferences persistence', (WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to settings
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      // Change theme mode
      await tester.tap(find.text('Tema Oscuro'));
      await tester.pumpAndSettle();

      // Change default practice mode
      await tester.tap(find.text('Modo por Defecto'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Discurso Libre'));
      await tester.pumpAndSettle();

      // Restart app (simulate)
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify preferences were persisted
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      
      expect(find.text('Tema Oscuro'), findsOneWidget);
    });
  });

  group('Performance Tests', () {
    testWidgets('App startup performance', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        ProviderScope(
          overrides: MockProviders.getTestOverrides(),
          child: const app.OratorApp(),
        ),
      );
      await tester.pumpAndSettle();

      stopwatch.stop();

      // Verify app starts within reasonable time (5 seconds)
      expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      
      // Verify home screen is displayed
      expect(find.text('Oratore'), findsOneWidget);
    });

    testWidgets('Large dataset handling', (WidgetTester tester) async {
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

      // Create large number of sessions
      final practiceService = container.read(practiceSessionServiceProvider);
      
      final stopwatch = Stopwatch()..start();
      
      for (int i = 0; i < 100; i++) {
        await practiceService.createSession(
          mode: PracticeMode.values[i % PracticeMode.values.length],
          duration: SessionDuration.medium,
          difficulty: DifficultyLevel.moderate,
          topic: 'Performance test topic $i',
        );
      }
      
      stopwatch.stop();

      // Verify bulk operations complete within reasonable time
      expect(stopwatch.elapsedMilliseconds, lessThan(10000));

      // Navigate to history and verify performance
      final historyStopwatch = Stopwatch()..start();
      
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      
      historyStopwatch.stop();

      // Verify history loads within reasonable time
      expect(historyStopwatch.elapsedMilliseconds, lessThan(3000));
      
      container.dispose();
    });
  });
}

/// Helper function to start a practice session
Future<void> _startPracticeSession(WidgetTester tester) async {
  // Navigate to practice setup
  await tester.tap(find.text('Comenzar Práctica').first);
  await tester.pumpAndSettle();

  // Configure session
  await tester.tap(find.byType(PracticeModeCard).first);
  await tester.pumpAndSettle();
  
  await tester.tap(find.text('3 min'));
  await tester.pumpAndSettle();
  
  await tester.tap(find.text('Relajado'));
  await tester.pumpAndSettle();

  // Start practice
  await tester.tap(find.text('Comenzar Práctica'));
  await tester.pumpAndSettle();

  // Start recording
  await tester.tap(find.text('Comenzar Grabación'));
  await tester.pumpAndSettle();
}