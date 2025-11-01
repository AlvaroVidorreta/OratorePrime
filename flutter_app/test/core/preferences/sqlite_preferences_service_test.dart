import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../lib/core/database/database_service.dart';
import '../../../lib/core/database/database_exceptions.dart';
import '../../../lib/core/preferences/sqlite_preferences_service.dart';
import '../../../lib/core/preferences/user_preferences.dart';
import '../../../lib/shared/models/enums.dart';

void main() {
  group('SqlitePreferencesService Integration Tests', () {
    late DatabaseService databaseService;
    late SqlitePreferencesService preferencesService;

    setUpAll(() {
      // Initialize FFI for testing
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      databaseService = DatabaseService.instance;
      preferencesService = SqlitePreferencesService(databaseService);
      
      // Clean up any existing database
      try {
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore if database doesn't exist
      }
      
      // Initialize database
      await databaseService.database;
    });

    tearDown(() async {
      try {
        await databaseService.close();
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore cleanup errors
      }
    });

    group('Preferences CRUD Operations', () {
      test('should return default preferences when none exist', () async {
        // Act
        final preferences = await preferencesService.getPreferences();

        // Assert
        expect(preferences, isNotNull);
        expect(preferences.isDarkMode, isFalse);
        expect(preferences.locale, equals('es'));
        expect(preferences.showOnboarding, isTrue);
        expect(preferences.recordingVolume, equals(1.0));
        expect(preferences.enableNotifications, isTrue);
        expect(preferences.allowAnalytics, isTrue);
      });

      test('should save and retrieve custom preferences', () async {
        // Arrange
        final customPreferences = UserPreferences.defaults().copyWith(
          defaultPracticeMode: PracticeMode.random,
          defaultDuration: SessionDuration.long,
          defaultDifficulty: DifficultyLevel.demanding,
          isDarkMode: true,
          locale: 'en',
          showOnboarding: false,
          recordingVolume: 0.8,
          enableNotifications: false,
          allowAnalytics: false,
        );

        // Act
        await preferencesService.savePreferences(customPreferences);
        final retrievedPreferences = await preferencesService.getPreferences();

        // Assert
        expect(retrievedPreferences.defaultPracticeMode, equals(PracticeMode.random));
        expect(retrievedPreferences.defaultDuration, equals(SessionDuration.long));
        expect(retrievedPreferences.defaultDifficulty, equals(DifficultyLevel.demanding));
        expect(retrievedPreferences.isDarkMode, isTrue);
        expect(retrievedPreferences.locale, equals('en'));
        expect(retrievedPreferences.showOnboarding, isFalse);
        expect(retrievedPreferences.recordingVolume, equals(0.8));
        expect(retrievedPreferences.enableNotifications, isFalse);
        expect(retrievedPreferences.allowAnalytics, isFalse);
      });

      test('should reset preferences to defaults', () async {
        // Arrange
        final customPreferences = UserPreferences.defaults().copyWith(
          isDarkMode: true,
          locale: 'en',
          showOnboarding: false,
        );
        await preferencesService.savePreferences(customPreferences);

        // Verify custom preferences are saved
        var preferences = await preferencesService.getPreferences();
        expect(preferences.isDarkMode, isTrue);
        expect(preferences.locale, equals('en'));
        expect(preferences.showOnboarding, isFalse);

        // Act
        await preferencesService.resetToDefaults();

        // Assert
        preferences = await preferencesService.getPreferences();
        expect(preferences.isDarkMode, isFalse);
        expect(preferences.locale, equals('es'));
        expect(preferences.showOnboarding, isTrue);
      });

      test('should cache preferences for performance', () async {
        // Arrange
        final customPreferences = UserPreferences.defaults().copyWith(
          isDarkMode: true,
        );
        await preferencesService.savePreferences(customPreferences);

        // Act - First call should load from database
        final preferences1 = await preferencesService.getPreferences();
        
        // Second call should use cache
        final preferences2 = await preferencesService.getPreferences();

        // Assert
        expect(preferences1.isDarkMode, isTrue);
        expect(preferences2.isDarkMode, isTrue);
        expect(identical(preferences1, preferences2), isTrue); // Same cached instance
      });
    });

    group('Individual Preference Operations', () {
      test('should get and set individual preference values', () async {
        // Act - Set values
        await preferencesService.setValue('test_string', 'hello');
        await preferencesService.setValue('test_int', 42);
        await preferencesService.setValue('test_double', 3.14);
        await preferencesService.setValue('test_bool', true);

        // Act - Get values
        final stringValue = await preferencesService.getValue<String>('test_string');
        final intValue = await preferencesService.getValue<int>('test_int');
        final doubleValue = await preferencesService.getValue<double>('test_double');
        final boolValue = await preferencesService.getValue<bool>('test_bool');

        // Assert
        expect(stringValue, equals('hello'));
        expect(intValue, equals(42));
        expect(doubleValue, equals(3.14));
        expect(boolValue, isTrue);
      });

      test('should return null for non-existent preference', () async {
        // Act
        final value = await preferencesService.getValue<String>('non_existent_key');

        // Assert
        expect(value, isNull);
      });

      test('should remove individual preference values', () async {
        // Arrange
        await preferencesService.setValue('test_key', 'test_value');
        
        // Verify value exists
        var value = await preferencesService.getValue<String>('test_key');
        expect(value, equals('test_value'));

        // Act
        await preferencesService.removeValue('test_key');

        // Assert
        value = await preferencesService.getValue<String>('test_key');
        expect(value, isNull);
      });

      test('should check if preference exists', () async {
        // Arrange
        await preferencesService.setValue('existing_key', 'value');

        // Act
        final exists = await preferencesService.hasValue('existing_key');
        final notExists = await preferencesService.hasValue('non_existent_key');

        // Assert
        expect(exists, isTrue);
        expect(notExists, isFalse);
      });

      test('should get all preference keys', () async {
        // Arrange
        await preferencesService.setValue('key1', 'value1');
        await preferencesService.setValue('key2', 'value2');
        await preferencesService.setValue('key3', 'value3');

        // Act
        final keys = await preferencesService.getAllKeys();

        // Assert
        expect(keys.length, greaterThanOrEqualTo(3));
        expect(keys, contains('key1'));
        expect(keys, contains('key2'));
        expect(keys, contains('key3'));
      });

      test('should clear all preferences', () async {
        // Arrange
        await preferencesService.setValue('key1', 'value1');
        await preferencesService.setValue('key2', 'value2');
        
        // Verify preferences exist
        var keys = await preferencesService.getAllKeys();
        expect(keys.length, greaterThanOrEqualTo(2));

        // Act
        await preferencesService.clearAll();

        // Assert
        keys = await preferencesService.getAllKeys();
        expect(keys, isEmpty);
      });
    });

    group('Convenience Methods', () {
      test('should handle practice mode preferences', () async {
        // Act
        await preferencesService.setDefaultPracticeMode(PracticeMode.debate);
        final mode = await preferencesService.getDefaultPracticeMode();

        // Assert
        expect(mode, equals(PracticeMode.debate));
      });

      test('should handle duration preferences', () async {
        // Act
        await preferencesService.setDefaultDuration(SessionDuration.long);
        final duration = await preferencesService.getDefaultDuration();

        // Assert
        expect(duration, equals(SessionDuration.long));
      });

      test('should handle difficulty preferences', () async {
        // Act
        await preferencesService.setDefaultDifficulty(DifficultyLevel.demanding);
        final difficulty = await preferencesService.getDefaultDifficulty();

        // Assert
        expect(difficulty, equals(DifficultyLevel.demanding));
      });

      test('should handle dark mode preferences', () async {
        // Act
        await preferencesService.setDarkMode(true);
        final isDarkMode = await preferencesService.isDarkMode();

        // Assert
        expect(isDarkMode, isTrue);
      });

      test('should handle locale preferences', () async {
        // Act
        await preferencesService.setLocale('en');
        final locale = await preferencesService.getLocale();

        // Assert
        expect(locale, equals('en'));
      });

      test('should handle onboarding preferences', () async {
        // Act
        await preferencesService.setShowOnboarding(false);
        final showOnboarding = await preferencesService.shouldShowOnboarding();

        // Assert
        expect(showOnboarding, isFalse);
      });

      test('should handle notification preferences', () async {
        // Act
        await preferencesService.setNotificationsEnabled(false);
        final enabled = await preferencesService.areNotificationsEnabled();

        // Assert
        expect(enabled, isFalse);
      });

      test('should handle daily reminder preferences', () async {
        // Act
        await preferencesService.setDailyRemindersEnabled(true);
        await preferencesService.setDailyReminderTime(14, 30);
        
        final enabled = await preferencesService.areDailyRemindersEnabled();
        final time = await preferencesService.getDailyReminderTime();

        // Assert
        expect(enabled, isTrue);
        expect(time.hour, equals(14));
        expect(time.minute, equals(30));
      });

      test('should handle analytics preferences', () async {
        // Act
        await preferencesService.setAnalyticsAllowed(false);
        final allowed = await preferencesService.isAnalyticsAllowed();

        // Assert
        expect(allowed, isFalse);
      });

      test('should handle crash reporting preferences', () async {
        // Act
        await preferencesService.setCrashReportingAllowed(false);
        final allowed = await preferencesService.isCrashReportingAllowed();

        // Assert
        expect(allowed, isFalse);
      });

      test('should handle session history preferences', () async {
        // Act
        await preferencesService.setKeepSessionHistory(false);
        await preferencesService.setMaxHistoryDays(30);
        
        final keepHistory = await preferencesService.shouldKeepSessionHistory();
        final maxDays = await preferencesService.getMaxHistoryDays();

        // Assert
        expect(keepHistory, isFalse);
        expect(maxDays, equals(30));
      });

      test('should handle audio preferences', () async {
        // Act
        await preferencesService.setRecordingVolume(0.7);
        await preferencesService.setAudioFeedbackEnabled(false);
        await preferencesService.setVibrationEnabled(false);
        
        final volume = await preferencesService.getRecordingVolume();
        final audioFeedback = await preferencesService.isAudioFeedbackEnabled();
        final vibration = await preferencesService.isVibrationEnabled();

        // Assert
        expect(volume, equals(0.7));
        expect(audioFeedback, isFalse);
        expect(vibration, isFalse);
      });

      test('should handle UI preferences', () async {
        // Act
        await preferencesService.setAnimationsEnabled(false);
        await preferencesService.setHapticFeedbackEnabled(false);
        await preferencesService.setCacheSize(50);
        
        final animations = await preferencesService.areAnimationsEnabled();
        final haptic = await preferencesService.isHapticFeedbackEnabled();
        final cacheSize = await preferencesService.getCacheSize();

        // Assert
        expect(animations, isFalse);
        expect(haptic, isFalse);
        expect(cacheSize, equals(50));
      });
    });

    group('Error Handling', () {
      test('should handle database errors gracefully', () async {
        // This test verifies error handling by trying to access a corrupted database
        // Since SQLite automatically reinitializes, we'll test with invalid data instead
        
        // Arrange - Insert invalid data directly
        final db = await databaseService.database;
        await db.insert('user_preferences', {
          'key': 'user_preferences',
          'value': 'invalid json {',
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        });

        // Act & Assert
        expect(
          () => preferencesService.getPreferences(),
          throwsA(isA<DatabaseQueryException>()),
        );
      });

      test('should handle invalid JSON in preferences', () async {
        // This test is now covered by the previous test
        // We'll test a different error scenario - invalid preference key access
        
        // Act & Assert - Test accessing non-existent preference
        final value = await preferencesService.getValue<String>('non_existent_key');
        expect(value, isNull);
      });
    });

    group('Performance', () {
      test('should handle large number of individual preferences', () async {
        // Arrange & Act
        const numPreferences = 1000;
        for (int i = 0; i < numPreferences; i++) {
          await preferencesService.setValue('key_$i', 'value_$i');
        }

        // Assert
        final keys = await preferencesService.getAllKeys();
        expect(keys.length, greaterThanOrEqualTo(numPreferences));
      });

      test('should maintain performance with frequent preference updates', () async {
        // Act - Perform multiple rapid updates
        for (int i = 0; i < 100; i++) {
          await preferencesService.setDarkMode(i % 2 == 0);
        }

        // Assert
        final isDarkMode = await preferencesService.isDarkMode();
        expect(isDarkMode, isFalse); // Last update was false (99 % 2 == 1)
      });
    });
  });
}