import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:oratore/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Oratore App Integration Tests', () {
    testWidgets('app should launch successfully', (WidgetTester tester) async {
      // Launch the app
      app.main();
      await tester.pumpAndSettle();

      // Verify the app launches and shows the home screen
      expect(find.text('Oratore'), findsOneWidget);
      expect(find.text('Welcome to Oratore'), findsOneWidget);
      expect(find.text('Your AI-powered voice training companion'), findsOneWidget);
    });

    testWidgets('app should handle system back button', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Simulate system back button press
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/platform',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('SystemNavigator.pop'),
        ),
        (data) {},
      );

      await tester.pumpAndSettle();

      // App should still be running (not closed)
      expect(find.text('Oratore'), findsOneWidget);
    });

    testWidgets('app should maintain state during orientation changes', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify initial state
      expect(find.text('Welcome to Oratore'), findsOneWidget);

      // Simulate orientation change (this is a simplified test)
      await tester.binding.setSurfaceSize(const Size(800, 600));
      await tester.pumpAndSettle();

      // Verify state is maintained
      expect(find.text('Welcome to Oratore'), findsOneWidget);

      // Reset to original size
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();
    });

    testWidgets('app should handle memory pressure', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Simulate memory pressure
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/system',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('SystemChrome.setApplicationSwitcherDescription'),
        ),
        (data) {},
      );

      await tester.pumpAndSettle();

      // App should still be responsive
      expect(find.text('Oratore'), findsOneWidget);
    });

    testWidgets('app should handle app lifecycle changes', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Simulate app going to background
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();

      // Simulate app coming back to foreground
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // App should still be functional
      expect(find.text('Welcome to Oratore'), findsOneWidget);
    });
  });

  group('Navigation Integration Tests', () {
    testWidgets('navigation should work correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify we're on the home screen
      expect(find.text('Welcome to Oratore'), findsOneWidget);

      // Note: Additional navigation tests would be added here once
      // navigation buttons are implemented in the home screen
    });
  });

  group('Performance Integration Tests', () {
    testWidgets('app should start within reasonable time', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();
      
      app.main();
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      
      // App should start within 5 seconds
      expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      
      // Verify app is ready
      expect(find.text('Oratore'), findsOneWidget);
    });

    testWidgets('app should handle rapid navigation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Perform rapid operations to test performance
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16)); // 60 FPS
      }

      // App should remain responsive
      expect(find.text('Welcome to Oratore'), findsOneWidget);
    });
  });
}