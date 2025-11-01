import 'dart:convert';
import 'package:sqflite/sqflite.dart';

import '../database/database_service.dart';
import '../database/database_exceptions.dart';
import '../utils/logger.dart';
import '../../shared/models/enums.dart';
import 'preferences_service.dart';
import 'user_preferences.dart';

/// SQLite implementation of PreferencesService
class SqlitePreferencesService implements PreferencesService {
  final DatabaseService _databaseService;
  
  static const String _tableName = DatabaseService.userPreferencesTable;
  static const String _preferencesKey = 'user_preferences';
  
  // Cache for frequently accessed preferences
  UserPreferences? _cachedPreferences;
  DateTime? _lastCacheUpdate;
  static const Duration _cacheTimeout = Duration(minutes: 5);
  
  SqlitePreferencesService(this._databaseService);
  
  @override
  Future<UserPreferences> getPreferences() async {
    try {
      // Check cache first
      if (_cachedPreferences != null && 
          _lastCacheUpdate != null &&
          DateTime.now().difference(_lastCacheUpdate!) < _cacheTimeout) {
        Logger.debug('Returning cached preferences');
        return _cachedPreferences!;
      }
      
      Logger.debug('Loading preferences from database');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        where: 'key = ?',
        whereArgs: [_preferencesKey],
        limit: 1,
      );
      
      UserPreferences preferences;
      if (results.isEmpty) {
        Logger.info('No preferences found, using defaults');
        preferences = UserPreferences.defaults();
        // Save defaults to database
        await savePreferences(preferences);
      } else {
        final preferencesJson = jsonDecode(results.first['value'] as String);
        preferences = UserPreferences.fromJson(preferencesJson);
        Logger.debug('Loaded preferences from database');
      }
      
      // Update cache
      _cachedPreferences = preferences;
      _lastCacheUpdate = DateTime.now();
      
      return preferences;
    } catch (e) {
      Logger.error('Failed to load preferences: $e');
      throw DatabaseQueryException(
        'Failed to load user preferences',
        'SELECT FROM $_tableName WHERE key = ?',
        arguments: [_preferencesKey],
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      Logger.debug('Saving preferences to database');
      
      final db = await _databaseService.database;
      
      final preferencesData = {
        'key': _preferencesKey,
        'value': jsonEncode(preferences.toJson()),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      };
      
      await db.insert(
        _tableName,
        preferencesData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      // Update cache
      _cachedPreferences = preferences;
      _lastCacheUpdate = DateTime.now();
      
      Logger.info('Preferences saved successfully');
    } catch (e) {
      Logger.error('Failed to save preferences: $e');
      throw DatabaseQueryException(
        'Failed to save user preferences',
        'INSERT INTO $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> resetToDefaults() async {
    try {
      Logger.info('Resetting preferences to defaults');
      
      final defaults = UserPreferences.defaults();
      await savePreferences(defaults);
      
      Logger.info('Preferences reset to defaults successfully');
    } catch (e) {
      Logger.error('Failed to reset preferences to defaults: $e');
      rethrow;
    }
  }
  
  @override
  Future<T?> getValue<T>(String key) async {
    try {
      Logger.debug('Getting preference value for key: $key');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        columns: ['value'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      
      if (results.isEmpty) {
        Logger.debug('No value found for key: $key');
        return null;
      }
      
      final valueString = results.first['value'] as String;
      
      // Try to parse the value based on type T
      try {
        final value = _parseValue<T>(valueString);
        Logger.debug('Retrieved value for key $key: $value');
        return value;
      } catch (e) {
        Logger.warning('Failed to parse value for key $key: $e');
        return null;
      }
    } catch (e) {
      Logger.error('Failed to get value for key $key: $e');
      throw DatabaseQueryException(
        'Failed to get preference value',
        'SELECT value FROM $_tableName WHERE key = ?',
        arguments: [key],
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> setValue<T>(String key, T value) async {
    try {
      Logger.debug('Setting preference value for key: $key');
      
      final db = await _databaseService.database;
      
      final valueString = _serializeValue(value);
      
      final data = {
        'key': key,
        'value': valueString,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      };
      
      await db.insert(
        _tableName,
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      // Invalidate cache if this affects main preferences
      if (key == _preferencesKey) {
        _cachedPreferences = null;
        _lastCacheUpdate = null;
      }
      
      Logger.debug('Set value for key $key successfully');
    } catch (e) {
      Logger.error('Failed to set value for key $key: $e');
      throw DatabaseQueryException(
        'Failed to set preference value',
        'INSERT INTO $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> removeValue(String key) async {
    try {
      Logger.debug('Removing preference value for key: $key');
      
      final db = await _databaseService.database;
      
      final rowsAffected = await db.delete(
        _tableName,
        where: 'key = ?',
        whereArgs: [key],
      );
      
      if (rowsAffected == 0) {
        Logger.debug('No value found to remove for key: $key');
      } else {
        Logger.debug('Removed value for key $key successfully');
      }
      
      // Invalidate cache if this affects main preferences
      if (key == _preferencesKey) {
        _cachedPreferences = null;
        _lastCacheUpdate = null;
      }
    } catch (e) {
      Logger.error('Failed to remove value for key $key: $e');
      throw DatabaseQueryException(
        'Failed to remove preference value',
        'DELETE FROM $_tableName WHERE key = ?',
        arguments: [key],
        originalError: e,
      );
    }
  }
  
  @override
  Future<bool> hasValue(String key) async {
    try {
      Logger.debug('Checking if preference exists for key: $key');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        columns: ['key'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      
      final exists = results.isNotEmpty;
      Logger.debug('Preference exists for key $key: $exists');
      return exists;
    } catch (e) {
      Logger.error('Failed to check if preference exists for key $key: $e');
      throw DatabaseQueryException(
        'Failed to check preference existence',
        'SELECT key FROM $_tableName WHERE key = ?',
        arguments: [key],
        originalError: e,
      );
    }
  }
  
  @override
  Future<List<String>> getAllKeys() async {
    try {
      Logger.debug('Getting all preference keys');
      
      final db = await _databaseService.database;
      
      final results = await db.query(
        _tableName,
        columns: ['key'],
        orderBy: 'key ASC',
      );
      
      final keys = results.map((row) => row['key'] as String).toList();
      Logger.debug('Retrieved ${keys.length} preference keys');
      return keys;
    } catch (e) {
      Logger.error('Failed to get all preference keys: $e');
      throw DatabaseQueryException(
        'Failed to get all preference keys',
        'SELECT key FROM $_tableName',
        originalError: e,
      );
    }
  }
  
  @override
  Future<void> clearAll() async {
    try {
      Logger.info('Clearing all preferences');
      
      final db = await _databaseService.database;
      
      final rowsAffected = await db.delete(_tableName);
      
      // Clear cache
      _cachedPreferences = null;
      _lastCacheUpdate = null;
      
      Logger.info('Cleared $rowsAffected preferences');
    } catch (e) {
      Logger.error('Failed to clear all preferences: $e');
      throw DatabaseQueryException(
        'Failed to clear all preferences',
        'DELETE FROM $_tableName',
        originalError: e,
      );
    }
  }
  
  // Convenience methods for common preferences
  
  @override
  Future<PracticeMode?> getDefaultPracticeMode() async {
    final preferences = await getPreferences();
    return preferences.defaultPracticeMode;
  }
  
  @override
  Future<void> setDefaultPracticeMode(PracticeMode? mode) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(defaultPracticeMode: mode));
  }
  
  @override
  Future<SessionDuration?> getDefaultDuration() async {
    final preferences = await getPreferences();
    return preferences.defaultDuration;
  }
  
  @override
  Future<void> setDefaultDuration(SessionDuration? duration) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(defaultDuration: duration));
  }
  
  @override
  Future<DifficultyLevel?> getDefaultDifficulty() async {
    final preferences = await getPreferences();
    return preferences.defaultDifficulty;
  }
  
  @override
  Future<void> setDefaultDifficulty(DifficultyLevel? difficulty) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(defaultDifficulty: difficulty));
  }
  
  @override
  Future<bool> isDarkMode() async {
    final preferences = await getPreferences();
    return preferences.isDarkMode;
  }
  
  @override
  Future<void> setDarkMode(bool isDark) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(isDarkMode: isDark));
  }
  
  @override
  Future<String> getLocale() async {
    final preferences = await getPreferences();
    return preferences.locale;
  }
  
  @override
  Future<void> setLocale(String locale) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(locale: locale));
  }
  
  @override
  Future<bool> shouldShowOnboarding() async {
    final preferences = await getPreferences();
    return preferences.showOnboarding;
  }
  
  @override
  Future<void> setShowOnboarding(bool show) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(showOnboarding: show));
  }
  
  @override
  Future<bool> areNotificationsEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableNotifications;
  }
  
  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableNotifications: enabled));
  }
  
  @override
  Future<bool> areDailyRemindersEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableDailyReminders;
  }
  
  @override
  Future<void> setDailyRemindersEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableDailyReminders: enabled));
  }
  
  @override
  Future<({int hour, int minute})> getDailyReminderTime() async {
    final preferences = await getPreferences();
    return (hour: preferences.dailyReminderHour, minute: preferences.dailyReminderMinute);
  }
  
  @override
  Future<void> setDailyReminderTime(int hour, int minute) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(
      dailyReminderHour: hour,
      dailyReminderMinute: minute,
    ));
  }
  
  @override
  Future<bool> isAnalyticsAllowed() async {
    final preferences = await getPreferences();
    return preferences.allowAnalytics;
  }
  
  @override
  Future<void> setAnalyticsAllowed(bool allowed) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(allowAnalytics: allowed));
  }
  
  @override
  Future<bool> isCrashReportingAllowed() async {
    final preferences = await getPreferences();
    return preferences.allowCrashReporting;
  }
  
  @override
  Future<void> setCrashReportingAllowed(bool allowed) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(allowCrashReporting: allowed));
  }
  
  @override
  Future<bool> shouldKeepSessionHistory() async {
    final preferences = await getPreferences();
    return preferences.keepSessionHistory;
  }
  
  @override
  Future<void> setKeepSessionHistory(bool keep) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(keepSessionHistory: keep));
  }
  
  @override
  Future<int> getMaxHistoryDays() async {
    final preferences = await getPreferences();
    return preferences.maxHistoryDays;
  }
  
  @override
  Future<void> setMaxHistoryDays(int days) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(maxHistoryDays: days));
  }
  
  @override
  Future<double> getRecordingVolume() async {
    final preferences = await getPreferences();
    return preferences.recordingVolume;
  }
  
  @override
  Future<void> setRecordingVolume(double volume) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(recordingVolume: volume));
  }
  
  @override
  Future<bool> isAudioFeedbackEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableAudioFeedback;
  }
  
  @override
  Future<void> setAudioFeedbackEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableAudioFeedback: enabled));
  }
  
  @override
  Future<bool> isVibrationEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableVibration;
  }
  
  @override
  Future<void> setVibrationEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableVibration: enabled));
  }
  
  @override
  Future<bool> areAnimationsEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableAnimations;
  }
  
  @override
  Future<void> setAnimationsEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableAnimations: enabled));
  }
  
  @override
  Future<bool> isHapticFeedbackEnabled() async {
    final preferences = await getPreferences();
    return preferences.enableHapticFeedback;
  }
  
  @override
  Future<void> setHapticFeedbackEnabled(bool enabled) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(enableHapticFeedback: enabled));
  }
  
  @override
  Future<int> getCacheSize() async {
    final preferences = await getPreferences();
    return preferences.cacheSize;
  }
  
  @override
  Future<void> setCacheSize(int sizeInMB) async {
    final preferences = await getPreferences();
    await savePreferences(preferences.copyWith(cacheSize: sizeInMB));
  }
  
  /// Parse a string value to the specified type
  T? _parseValue<T>(String valueString) {
    try {
      if (T == String) {
        return valueString as T;
      } else if (T == int) {
        return int.parse(valueString) as T;
      } else if (T == double) {
        return double.parse(valueString) as T;
      } else if (T == bool) {
        return (valueString.toLowerCase() == 'true') as T;
      } else {
        // Try to parse as JSON for complex types
        final jsonValue = jsonDecode(valueString);
        return jsonValue as T;
      }
    } catch (e) {
      Logger.warning('Failed to parse value "$valueString" as type $T: $e');
      return null;
    }
  }
  
  /// Serialize a value to string for storage
  String _serializeValue<T>(T value) {
    if (value is String) {
      return value;
    } else if (value is int || value is double || value is bool) {
      return value.toString();
    } else {
      // Serialize complex types as JSON
      return jsonEncode(value);
    }
  }
}