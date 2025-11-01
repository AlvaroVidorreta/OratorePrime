import 'user_preferences.dart';
import '../../shared/models/enums.dart';

/// Abstract service for managing user preferences
abstract class PreferencesService {
  /// Get all user preferences
  Future<UserPreferences> getPreferences();
  
  /// Save all user preferences
  Future<void> savePreferences(UserPreferences preferences);
  
  /// Reset preferences to defaults
  Future<void> resetToDefaults();
  
  /// Get a specific preference value by key
  Future<T?> getValue<T>(String key);
  
  /// Set a specific preference value by key
  Future<void> setValue<T>(String key, T value);
  
  /// Remove a specific preference
  Future<void> removeValue(String key);
  
  /// Check if a preference exists
  Future<bool> hasValue(String key);
  
  /// Get all preference keys
  Future<List<String>> getAllKeys();
  
  /// Clear all preferences
  Future<void> clearAll();
  
  // Convenience methods for common preferences
  
  /// Get default practice mode
  Future<PracticeMode?> getDefaultPracticeMode();
  
  /// Set default practice mode
  Future<void> setDefaultPracticeMode(PracticeMode? mode);
  
  /// Get default session duration
  Future<SessionDuration?> getDefaultDuration();
  
  /// Set default session duration
  Future<void> setDefaultDuration(SessionDuration? duration);
  
  /// Get default difficulty level
  Future<DifficultyLevel?> getDefaultDifficulty();
  
  /// Set default difficulty level
  Future<void> setDefaultDifficulty(DifficultyLevel? difficulty);
  
  /// Get dark mode preference
  Future<bool> isDarkMode();
  
  /// Set dark mode preference
  Future<void> setDarkMode(bool isDark);
  
  /// Get locale preference
  Future<String> getLocale();
  
  /// Set locale preference
  Future<void> setLocale(String locale);
  
  /// Get onboarding visibility
  Future<bool> shouldShowOnboarding();
  
  /// Set onboarding visibility
  Future<void> setShowOnboarding(bool show);
  
  /// Get notification preferences
  Future<bool> areNotificationsEnabled();
  
  /// Set notification preferences
  Future<void> setNotificationsEnabled(bool enabled);
  
  /// Get daily reminder preferences
  Future<bool> areDailyRemindersEnabled();
  
  /// Set daily reminder preferences
  Future<void> setDailyRemindersEnabled(bool enabled);
  
  /// Get daily reminder time
  Future<({int hour, int minute})> getDailyReminderTime();
  
  /// Set daily reminder time
  Future<void> setDailyReminderTime(int hour, int minute);
  
  /// Get analytics preference
  Future<bool> isAnalyticsAllowed();
  
  /// Set analytics preference
  Future<void> setAnalyticsAllowed(bool allowed);
  
  /// Get crash reporting preference
  Future<bool> isCrashReportingAllowed();
  
  /// Set crash reporting preference
  Future<void> setCrashReportingAllowed(bool allowed);
  
  /// Get session history preference
  Future<bool> shouldKeepSessionHistory();
  
  /// Set session history preference
  Future<void> setKeepSessionHistory(bool keep);
  
  /// Get maximum history days
  Future<int> getMaxHistoryDays();
  
  /// Set maximum history days
  Future<void> setMaxHistoryDays(int days);
  
  /// Get recording volume
  Future<double> getRecordingVolume();
  
  /// Set recording volume
  Future<void> setRecordingVolume(double volume);
  
  /// Get audio feedback preference
  Future<bool> isAudioFeedbackEnabled();
  
  /// Set audio feedback preference
  Future<void> setAudioFeedbackEnabled(bool enabled);
  
  /// Get vibration preference
  Future<bool> isVibrationEnabled();
  
  /// Set vibration preference
  Future<void> setVibrationEnabled(bool enabled);
  
  /// Get animations preference
  Future<bool> areAnimationsEnabled();
  
  /// Set animations preference
  Future<void> setAnimationsEnabled(bool enabled);
  
  /// Get haptic feedback preference
  Future<bool> isHapticFeedbackEnabled();
  
  /// Set haptic feedback preference
  Future<void> setHapticFeedbackEnabled(bool enabled);
  
  /// Get cache size preference
  Future<int> getCacheSize();
  
  /// Set cache size preference
  Future<void> setCacheSize(int sizeInMB);
}