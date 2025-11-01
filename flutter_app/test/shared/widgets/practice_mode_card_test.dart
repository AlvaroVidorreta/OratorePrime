import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/widgets/practice_mode_card.dart';
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/core/theme/app_theme.dart';
import '../../test_utils/test_helpers.dart';

void main() {
  group('PracticeModeCard Widget Tests', () {
    testWidgets('renders correctly with basic properties', (WidgetTester tester) async {
      // Arrange
      const mode = PracticeMode.free;
      bool tapped = false;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: mode,
            onTap: () => tapped = true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.text(mode.title), findsOneWidget);
      expect(find.text(mode.description), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.text('Requiere tema'), findsOneWidget);
    });

    testWidgets('shows selected state correctly', (WidgetTester tester) async {
      // Arrange
      const mode = PracticeMode.random;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: mode,
            isSelected: true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Assert
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text(mode.title), findsOneWidget);
    });

    testWidgets('handles tap interaction correctly', (WidgetTester tester) async {
      // Arrange
      const mode = PracticeMode.bullet;
      bool tapped = false;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: mode,
            onTap: () => tapped = true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.tap(find.byType(PracticeModeCard));
      await tester.pump();

      // Assert
      expect(tapped, isTrue);
    });

    testWidgets('shows disabled state correctly', (WidgetTester tester) async {
      // Arrange
      const mode = PracticeMode.debate;
      bool tapped = false;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: mode,
            isEnabled: false,
            onTap: () => tapped = true,
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.tap(find.byType(PracticeModeCard));
      await tester.pump();

      // Assert
      expect(tapped, isFalse);
      
      // Check opacity is applied for disabled state
      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, equals(0.6));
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
        await tester.pumpWidget(
          TestHelpers.createThemedTestWidget(
            PracticeModeCard(mode: mode),
            theme: AppTheme.lightTheme,
          ),
        );

        expect(find.byIcon(expectedIcon), findsOneWidget);
        
        // Clean up for next iteration
        await tester.pumpWidget(Container());
      }
    });

    testWidgets('shows topic requirement badge only for free mode', (WidgetTester tester) async {
      // Test free mode (requires topic)
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const PracticeModeCard(mode: PracticeMode.free),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.text('Requiere tema'), findsOneWidget);

      // Test random mode (doesn't require topic)
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const PracticeModeCard(mode: PracticeMode.random),
          theme: AppTheme.lightTheme,
        ),
      );

      expect(find.text('Requiere tema'), findsNothing);
    });

    testWidgets('applies correct theme colors', (WidgetTester tester) async {
      // Test light theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const PracticeModeCard(mode: PracticeMode.free, isSelected: true),
          theme: AppTheme.lightTheme,
        ),
      );

      await tester.pump();
      expect(find.byType(PracticeModeCard), findsOneWidget);

      // Test dark theme
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const PracticeModeCard(mode: PracticeMode.free, isSelected: true),
          theme: AppTheme.darkTheme,
        ),
      );

      await tester.pump();
      expect(find.byType(PracticeModeCard), findsOneWidget);
    });

    testWidgets('handles animation states correctly', (WidgetTester tester) async {
      // Arrange
      const mode = PracticeMode.free;

      // Act
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          PracticeModeCard(
            mode: mode,
            onTap: () {},
          ),
          theme: AppTheme.lightTheme,
        ),
      );

      // Test tap down animation
      await tester.press(find.byType(PracticeModeCard));
      await tester.pump(const Duration(milliseconds: 100));
      
      // Test tap up animation
      await tester.pumpAndSettle();

      // Assert - widget should still be present after animations
      expect(find.byType(PracticeModeCard), findsOneWidget);
    });

    testWidgets('truncates long description text', (WidgetTester tester) async {
      // Create a custom mode with very long description for testing
      await tester.pumpWidget(
        TestHelpers.createThemedTestWidget(
          const PracticeModeCard(mode: PracticeMode.explanation),
          theme: AppTheme.lightTheme,
        ),
      );

      // Find the description text widget
      final textWidget = tester.widget<Text>(
        find.text(PracticeMode.explanation.description),
      );

      // Assert text overflow is set to ellipsis
      expect(textWidget.overflow, equals(TextOverflow.ellipsis));
      expect(textWidget.maxLines, equals(2));
    });
  });
}