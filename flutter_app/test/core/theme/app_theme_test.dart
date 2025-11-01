import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/core/theme/app_theme.dart';
import 'package:oratore/core/theme/app_colors.dart';
import 'package:oratore/core/theme/app_dimensions.dart';

void main() {
  group('AppTheme Tests', () {
    group('Light Theme', () {
      testWidgets('applies light theme correctly', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Text('Test'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Test')));
        expect(theme.brightness, equals(Brightness.light));
        expect(theme.useMaterial3, isTrue);
      });

      testWidgets('has correct color scheme for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Text('Test'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Test')));
        final colorScheme = theme.colorScheme;
        
        expect(colorScheme.primary, equals(AppColors.primary));
        expect(colorScheme.onPrimary, equals(Colors.white));
        expect(colorScheme.secondary, equals(AppColors.secondary));
        expect(colorScheme.surface, equals(AppColors.surfaceLight));
        expect(colorScheme.onSurface, equals(AppColors.textPrimaryLight));
        expect(colorScheme.background, equals(AppColors.backgroundLight));
        expect(colorScheme.error, equals(AppColors.error));
      });

      testWidgets('has correct app bar theme for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Test')),
              body: const Text('Body'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Body')));
        final appBarTheme = theme.appBarTheme;
        
        expect(appBarTheme.backgroundColor, equals(AppColors.backgroundLight));
        expect(appBarTheme.foregroundColor, equals(AppColors.textPrimaryLight));
        expect(appBarTheme.elevation, equals(0));
        expect(appBarTheme.centerTitle, isTrue);
      });

      testWidgets('has correct button themes for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
                  OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                ],
              ),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Elevated')));
        
        // Check elevated button theme
        final elevatedButtonTheme = theme.elevatedButtonTheme;
        expect(elevatedButtonTheme.style?.backgroundColor?.resolve({}), 
               equals(AppColors.primary));
        expect(elevatedButtonTheme.style?.foregroundColor?.resolve({}), 
               equals(Colors.white));

        // Check outlined button theme
        final outlinedButtonTheme = theme.outlinedButtonTheme;
        expect(outlinedButtonTheme.style?.foregroundColor?.resolve({}), 
               equals(AppColors.primary));
      });

      testWidgets('has correct card theme for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Card(child: Text('Card')),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Card')));
        final cardTheme = theme.cardTheme;
        
        expect(cardTheme.color, equals(AppColors.surfaceLight));
        expect(cardTheme.elevation, equals(2));
        expect(cardTheme.shape, isA<RoundedRectangleBorder>());
      });

      testWidgets('has correct input decoration theme for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: TextField(decoration: InputDecoration(hintText: 'Input')),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.byType(TextField)));
        final inputTheme = theme.inputDecorationTheme;
        
        expect(inputTheme.filled, isTrue);
        expect(inputTheme.fillColor, equals(AppColors.neutral100));
        expect(inputTheme.border, isA<OutlineInputBorder>());
        expect(inputTheme.focusedBorder, isA<OutlineInputBorder>());
      });
    });

    group('Dark Theme', () {
      testWidgets('applies dark theme correctly', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Text('Test'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Test')));
        expect(theme.brightness, equals(Brightness.dark));
        expect(theme.useMaterial3, isTrue);
      });

      testWidgets('has correct color scheme for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Text('Test'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Test')));
        final colorScheme = theme.colorScheme;
        
        expect(colorScheme.primary, equals(AppColors.primaryLight));
        expect(colorScheme.onPrimary, equals(AppColors.neutral900));
        expect(colorScheme.secondary, equals(AppColors.secondaryLight));
        expect(colorScheme.surface, equals(AppColors.surfaceDark));
        expect(colorScheme.onSurface, equals(AppColors.textPrimaryDark));
        expect(colorScheme.background, equals(AppColors.backgroundDark));
        expect(colorScheme.error, equals(AppColors.error));
      });

      testWidgets('has correct app bar theme for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Test')),
              body: const Text('Body'),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Body')));
        final appBarTheme = theme.appBarTheme;
        
        expect(appBarTheme.backgroundColor, equals(AppColors.backgroundDark));
        expect(appBarTheme.foregroundColor, equals(AppColors.textPrimaryDark));
        expect(appBarTheme.elevation, equals(0));
        expect(appBarTheme.centerTitle, isTrue);
      });

      testWidgets('has correct button themes for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Column(
                children: [
                  ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
                  OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                ],
              ),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Elevated')));
        
        // Check elevated button theme
        final elevatedButtonTheme = theme.elevatedButtonTheme;
        expect(elevatedButtonTheme.style?.backgroundColor?.resolve({}), 
               equals(AppColors.primaryLight));
        expect(elevatedButtonTheme.style?.foregroundColor?.resolve({}), 
               equals(AppColors.neutral900));

        // Check outlined button theme
        final outlinedButtonTheme = theme.outlinedButtonTheme;
        expect(outlinedButtonTheme.style?.foregroundColor?.resolve({}), 
               equals(AppColors.primaryLight));
      });

      testWidgets('has correct card theme for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Card(child: Text('Card')),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Card')));
        final cardTheme = theme.cardTheme;
        
        expect(cardTheme.color, equals(AppColors.surfaceDark));
        expect(cardTheme.elevation, equals(2));
        expect(cardTheme.shape, isA<RoundedRectangleBorder>());
      });

      testWidgets('has correct input decoration theme for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: TextField(decoration: InputDecoration(hintText: 'Input')),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.byType(TextField)));
        final inputTheme = theme.inputDecorationTheme;
        
        expect(inputTheme.filled, isTrue);
        expect(inputTheme.fillColor, equals(AppColors.neutral800));
        expect(inputTheme.border, isA<OutlineInputBorder>());
        expect(inputTheme.focusedBorder, isA<OutlineInputBorder>());
      });
    });

    group('Text Theme', () {
      testWidgets('applies correct text colors for light theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  Text('Display Large', style: TextStyle(fontSize: 57)),
                  Text('Title Large', style: TextStyle(fontSize: 22)),
                  Text('Body Medium', style: TextStyle(fontSize: 14)),
                  Text('Label Small', style: TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Display Large')));
        final textTheme = theme.textTheme;
        
        expect(textTheme.displayLarge?.color, equals(AppColors.textPrimaryLight));
        expect(textTheme.titleLarge?.color, equals(AppColors.textPrimaryLight));
        expect(textTheme.bodyMedium?.color, equals(AppColors.textPrimaryLight));
        expect(textTheme.labelSmall?.color, equals(AppColors.textPrimaryLight));
      });

      testWidgets('applies correct text colors for dark theme', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  Text('Display Large', style: TextStyle(fontSize: 57)),
                  Text('Title Large', style: TextStyle(fontSize: 22)),
                  Text('Body Medium', style: TextStyle(fontSize: 14)),
                  Text('Label Small', style: TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ),
        );

        // Assert
        final theme = Theme.of(tester.element(find.text('Display Large')));
        final textTheme = theme.textTheme;
        
        expect(textTheme.displayLarge?.color, equals(AppColors.textPrimaryDark));
        expect(textTheme.titleLarge?.color, equals(AppColors.textPrimaryDark));
        expect(textTheme.bodyMedium?.color, equals(AppColors.textPrimaryDark));
        expect(textTheme.labelSmall?.color, equals(AppColors.textPrimaryDark));
      });
    });

    group('Responsive Behavior', () {
      testWidgets('theme works on different screen sizes', (WidgetTester tester) async {
        // Test small screen
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Text('Small Screen'),
            ),
          ),
        );

        expect(find.text('Small Screen'), findsOneWidget);

        // Test large screen
        tester.view.physicalSize = const Size(1200, 800);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Text('Large Screen'),
            ),
          ),
        );

        expect(find.text('Large Screen'), findsOneWidget);

        // Reset to default
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
      });
    });

    group('Theme Consistency', () {
      testWidgets('both themes have consistent structure', (WidgetTester tester) async {
        final lightTheme = AppTheme.lightTheme;
        final darkTheme = AppTheme.darkTheme;

        // Both themes should have the same structure
        expect(lightTheme.useMaterial3, equals(darkTheme.useMaterial3));
        expect(lightTheme.appBarTheme.elevation, equals(darkTheme.appBarTheme.elevation));
        expect(lightTheme.appBarTheme.centerTitle, equals(darkTheme.appBarTheme.centerTitle));
        expect(lightTheme.cardTheme.elevation, equals(darkTheme.cardTheme.elevation));
        
        // Input decoration themes should have same structure
        expect(lightTheme.inputDecorationTheme.filled, 
               equals(darkTheme.inputDecorationTheme.filled));
      });

      testWidgets('themes work with custom widgets', (WidgetTester tester) async {
        // Test that our custom widgets work with both themes
        final testWidget = Scaffold(
          appBar: AppBar(title: const Text('Test')),
          body: const Column(
            children: [
              Card(child: Text('Card')),
              ElevatedButton(onPressed: null, child: Text('Button')),
              TextField(decoration: InputDecoration(hintText: 'Input')),
            ],
          ),
        );

        // Test with light theme
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: testWidget,
          ),
        );

        expect(find.text('Test'), findsOneWidget);
        expect(find.text('Card'), findsOneWidget);
        expect(find.text('Button'), findsOneWidget);

        // Test with dark theme
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: testWidget,
          ),
        );

        expect(find.text('Test'), findsOneWidget);
        expect(find.text('Card'), findsOneWidget);
        expect(find.text('Button'), findsOneWidget);
      });
    });
  });
}