import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/preferences/user_preferences.dart';
import '../../../../core/preferences/preferences_service.dart';
import '../../../../core/services/app_service_locator.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/models/enums.dart';
import '../../../practice/data/services/practice_session_service.dart';

part 'settings_providers.g.dart';

/// Provider for user preferences
@riverpod
class UserPreferencesNotifier extends _$UserPreferencesNotifier {
  PreferencesService? _preferencesService;

  @override
  Future<UserPreferences> build() async {
    _preferencesService = ref.watch(preferencesServiceProvider);
    return await _loadPreferences();
  }

  Future<UserPreferences> _loadPreferences() async {
    try {
      Logger.info('Loading user preferences');
      
      if (_preferencesService == null) {
        return const UserPreferences();
      }

      final preferences = await _preferencesService!.getUserPreferences();
      Logger.info('User preferences loaded successfully');
      return preferences;
    } catch (e) {
      Logger.error('Failed to load user preferences', error: e);
      return const UserPreferences();
    }
  }

  /// Update theme mode
  Future<void> updateThemeMode(ThemeMode themeMode) async {
    try {
      Logger.info('Updating theme mode: $themeMode');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(themeMode: themeMode);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Theme mode updated successfully');
    } catch (e) {
      Logger.error('Failed to update theme mode', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Update default practice mode
  Future<void> updateDefaultPracticeMode(PracticeMode? mode) async {
    try {
      Logger.info('Updating default practice mode: $mode');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(defaultPracticeMode: mode);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Default practice mode updated successfully');
    } catch (e) {
      Logger.error('Failed to update default practice mode', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Update default session duration
  Future<void> updateDefaultSessionDuration(SessionDuration? duration) async {
    try {
      Logger.info('Updating default session duration: $duration');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(defaultSessionDuration: duration);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Default session duration updated successfully');
    } catch (e) {
      Logger.error('Failed to update default session duration', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Update default difficulty level
  Future<void> updateDefaultDifficultyLevel(DifficultyLevel? difficulty) async {
    try {
      Logger.info('Updating default difficulty level: $difficulty');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(defaultDifficultyLevel: difficulty);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Default difficulty level updated successfully');
    } catch (e) {
      Logger.error('Failed to update default difficulty level', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Update notifications enabled
  Future<void> updateNotificationsEnabled(bool enabled) async {
    try {
      Logger.info('Updating notifications enabled: $enabled');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(notificationsEnabled: enabled);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Notifications enabled updated successfully');
    } catch (e) {
      Logger.error('Failed to update notifications enabled', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Update analytics enabled
  Future<void> updateAnalyticsEnabled(bool enabled) async {
    try {
      Logger.info('Updating analytics enabled: $enabled');
      
      final currentPrefs = await future;
      final updatedPrefs = currentPrefs.copyWith(analyticsEnabled: enabled);
      
      await _preferencesService?.saveUserPreferences(updatedPrefs);
      state = AsyncValue.data(updatedPrefs);
      
      Logger.info('Analytics enabled updated successfully');
    } catch (e) {
      Logger.error('Failed to update analytics enabled', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Reset all preferences to defaults
  Future<void> resetToDefaults() async {
    try {
      Logger.info('Resetting preferences to defaults');
      
      const defaultPrefs = UserPreferences();
      await _preferencesService?.saveUserPreferences(defaultPrefs);
      state = const AsyncValue.data(defaultPrefs);
      
      Logger.info('Preferences reset to defaults successfully');
    } catch (e) {
      Logger.error('Failed to reset preferences to defaults', error: e);
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

/// Provider for app information
@riverpod
Future<AppInfo> appInfo(AppInfoRef ref) async {
  try {
    Logger.info('Loading app information');
    
    // This would typically come from package_info_plus or similar
    const appInfo = AppInfo(
      appName: 'Oratore',
      version: '1.0.0',
      buildNumber: '1',
      packageName: 'com.example.oratore',
    );
    
    Logger.info('App information loaded successfully');
    return appInfo;
  } catch (e) {
    Logger.error('Failed to load app information', error: e);
    rethrow;
  }
}

/// Provider for storage usage information
@riverpod
Future<StorageInfo> storageInfo(StorageInfoRef ref) async {
  try {
    Logger.info('Calculating storage usage');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final sessions = await practiceService.getAllSessions();
    
    final totalSessions = sessions.length;
    final completedSessions = sessions.where((s) => s.isCompleted).length;
    
    // Estimate storage usage (this is a rough calculation)
    final estimatedSize = totalSessions * 50; // ~50KB per session estimate
    
    final storageInfo = StorageInfo(
      totalSessions: totalSessions,
      completedSessions: completedSessions,
      estimatedSizeKB: estimatedSize,
    );
    
    Logger.info('Storage usage calculated: $storageInfo');
    return storageInfo;
  } catch (e) {
    Logger.error('Failed to calculate storage usage', error: e);
    rethrow;
  }
}

/// Provider for data export
@riverpod
class DataExportNotifier extends _$DataExportNotifier {
  @override
  AsyncValue<String?> build() {
    return const AsyncValue.data(null);
  }

  /// Export all session data
  Future<String> exportAllData() async {
    state = const AsyncValue.loading();
    
    try {
      Logger.info('Exporting all session data');
      
      final practiceService = ref.read(practiceSessionServiceProvider);
      final sessions = await practiceService.getAllSessions();
      
      // Convert sessions to JSON format
      final exportData = {
        'exportDate': DateTime.now().toIso8601String(),
        'totalSessions': sessions.length,
        'sessions': sessions.map((s) => s.toJson()).toList(),
      };
      
      // Convert to JSON string
      final jsonString = exportData.toString(); // In real app, use jsonEncode
      
      state = AsyncValue.data(jsonString);
      Logger.info('Session data exported successfully');
      return jsonString;
    } catch (e) {
      Logger.error('Failed to export session data', error: e);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }
}

/// Provider for data deletion
@riverpod
class DataDeletionNotifier extends _$DataDeletionNotifier {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// Delete all app data
  Future<void> deleteAllData() async {
    state = const AsyncValue.loading();
    
    try {
      Logger.info('Deleting all app data');
      
      final practiceService = ref.read(practiceSessionServiceProvider);
      await practiceService.deleteAllSessions();
      
      final preferencesService = ref.read(preferencesServiceProvider);
      await preferencesService.clearAllPreferences();
      
      // Refresh related providers
      ref.invalidate(userPreferencesNotifierProvider);
      ref.invalidate(storageInfoProvider);
      
      state = const AsyncValue.data(null);
      Logger.info('All app data deleted successfully');
    } catch (e) {
      Logger.error('Failed to delete all app data', error: e);
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }
}

/// App information
class AppInfo {
  final String appName;
  final String version;
  final String buildNumber;
  final String packageName;

  const AppInfo({
    required this.appName,
    required this.version,
    required this.buildNumber,
    required this.packageName,
  });

  @override
  String toString() {
    return 'AppInfo(appName: $appName, version: $version, buildNumber: $buildNumber, packageName: $packageName)';
  }
}

/// Storage usage information
class StorageInfo {
  final int totalSessions;
  final int completedSessions;
  final int estimatedSizeKB;

  const StorageInfo({
    required this.totalSessions,
    required this.completedSessions,
    required this.estimatedSizeKB,
  });

  String get formattedSize {
    if (estimatedSizeKB < 1024) {
      return '${estimatedSizeKB}KB';
    } else {
      final sizeMB = (estimatedSizeKB / 1024).toStringAsFixed(1);
      return '${sizeMB}MB';
    }
  }

  @override
  String toString() {
    return 'StorageInfo(totalSessions: $totalSessions, completedSessions: $completedSessions, estimatedSizeKB: $estimatedSizeKB)';
  }
}