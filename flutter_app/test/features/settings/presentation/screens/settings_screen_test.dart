import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:oratore/features/settings/presentation/screens/settings_screen.dart';
import 'package:oratore/core/preferences/preferences_service.dart';
import 'package:oratore/core/preferences/user_preferences.dart';
import 'package:oratore/core/database/database_service.dart';

import 'settings_screen_test.mocks.dart';

@GenerateMocks([PreferencesService, DatabaseService])
void main() {
  group('SettingsScreen', () {
    late MockPreferencesService mockPreferencesService;
    late MockDatabaseService mockDatabaseService;

    setUp(() {
      mockPreferencesService = MockPreferencesService();
      mockDatabaseService = MockDatabaseService();
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          databaseServiceProvider.overrideWithValue(mockDatabaseService),
          preferencesServiceProvider.overrideWithValue(mockPreferencesService),
        ],
        child: MaterialApp(
          home: const SettingsScreen(),
        ),
      );
    }

    testWidgets('displays loading indicator while loading preferences', (WidgetTester tester) async {
      // Arrange
      when(mockPreferencesService.getPreferences())
          .thenAnswer((_) => Future.delayed(const Duration(seconds: 1), () => UserPreferences.defaults()));

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays settings sections when preferences are loaded', (WidgetTester tester) async {
      // Arrange
      when(mockPreferencesService.getPreferences())
          .thenAnswer((_) async => UserPreferences.defaults());

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Configuración de Práctica'), findsOneWidget);
      expect(find.text('Apariencia'), findsOneWidget);
      expect(find.text('Audio y Retroalimentación'), findsOneWidget);
      expect(find.text('Notificaciones'), findsOneWidget);
      expect(find.text('Privacidad y Datos'), findsOneWidget);
      expect(find.text('Rendimiento'), findsOneWidget);
      expect(find.text('Acerca de'), findsOneWidget);
      expect(find.text('Restablecer'), findsOneWidget);
    });

    testWidgets('displays error message when preferences fail to load', (WidgetTester tester) async {
      // Arrange
      when(mockPreferencesService.getPreferences())
          .thenThrow(Exception('Database error'));

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Error al cargar configuración'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('shows app bar with correct title', (WidgetTester tester) async {
      // Arrange
      when(mockPreferencesService.getPreferences())
          .thenAnswer((_) async => UserPreferences.defaults());

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Configuración'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });
  });
}