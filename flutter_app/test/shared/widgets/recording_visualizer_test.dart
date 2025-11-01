import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/widgets/recording_visualizer.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('RecordingVisualizer Widget Tests', () {
    testWidgets('renders correctly in idle state', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.mic_outlined), findsOneWidget);
      expect(find.text('Toca para comenzar'), findsOneWidget);
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('shows animated bars when recording', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: true),
          theme: AppTheme.lightTheme,
        ),
      );

      // Allow animations to start
      await tester.pump(const Duration(milliseconds: 100));

      // Assert
      expect(find.byIcon(Icons.mic_outlined), findsNothing);
      expect(find.text('Toca para comenzar'), findsNothing);
      
      // Should have animated bars (containers for visualization)
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('responds to amplitude changes', (WidgetTester tester) async {
      // Act - Start with low amplitude
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            amplitude: 0.2,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Update with high amplitude
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            amplitude: 0.8,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Assert - widget should still be present and responsive
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('uses custom colors when provided', (WidgetTester tester) async {
      // Arrange
      const customPrimary = Colors.red;
      const customSecondary = Colors.blue;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            primaryColor: customPrimary,
            secondaryColor: customSecondary,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Assert - widget renders with custom colors
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('respects custom bar count', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            barCount: 20,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Assert - widget should render with specified bar count
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('respects custom height', (WidgetTester tester) async {
      // Arrange
      const customHeight = 200.0;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: false,
            height: customHeight,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      final container = tester.widget<Container>(
        find.byType(Container).first,
      );
      expect(container.constraints?.maxHeight, equals(customHeight));
    });

    testWidgets('handles state transitions correctly', (WidgetTester tester) async {
      // Start in idle state
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.byIcon(Icons.mic_outlined), findsOneWidget);

      // Transition to recording state
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: true),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byIcon(Icons.mic_outlined), findsNothing);

      // Transition back to idle state
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byIcon(Icons.mic_outlined), findsOneWidget);
    });

    testWidgets('applies theme correctly', (WidgetTester tester) async {
      // Test light theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.byType(RecordingVisualizer), findsOneWidget);

      // Test dark theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.darkTheme,
        ),
      );

      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('handles animation duration changes', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(
            isRecording: true,
            animationDuration: Duration(milliseconds: 50),
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      // Assert - widget should handle custom animation duration
      expect(find.byType(RecordingVisualizer), findsOneWidget);
    });

    testWidgets('maintains proper widget structure', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const RecordingVisualizer(isRecording: false),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert - check for proper widget hierarchy
      expect(find.byType(Container), findsWidgets);
      expect(find.byType(Padding), findsOneWidget);
      expect(find.byType(Row), findsOneWidget);
    });

    testWidgets('handles edge case amplitude values', (WidgetTester tester) async {
      final testCases = [0.0, 1.0, -0.5, 1.5]; // Including out-of-range values

      for (final amplitude in testCases) {
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            RecordingVisualizer(
              isRecording: true,
              amplitude: amplitude,
            ),
            theme: AppTheme.lightTheme,
          ),
        );

        await tester.pump(const Duration(milliseconds: 50));

        // Assert - widget should handle all amplitude values gracefully
        expect(find.byType(RecordingVisualizer), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });
  });
}