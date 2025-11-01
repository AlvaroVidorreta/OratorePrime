import 'package:json_annotation/json_annotation.dart';
import '../../shared/models/enums.dart';

part 'user_preferences.g.dart';

/// User preferences model for app settings
@JsonSerializable()
class UserPreferences {
  // Practice defaults
  final PracticeMode? defaultPracticeMode;
  final SessionDuration? defaultDuration;
  final DifficultyLevel? defaultDifficulty;
  
  // UI preferences
  final bool isDarkMode;
  final String locale;
  final bool showOnboarding;
  
  // Audio preferences
  final double recordingVolume;
  final bool enableAudioFeedback;
  final bool enableVibration;
  
  // Notification preferences
  final bool enableNotifications;
  final bool enableDailyReminders;
  final int dailyReminderHour; // 0-23
  final int dailyReminderMinute; // 0-59
  
  // Privacy preferences
  final bool allowAnalytics;
  final bool allowCrashReporting;
  final bool keepSessionHistory;
  final int maxHistoryDays; // 0 = unlimited
  
  // Performance preferences
  final bool enableAnimations;
  final bool enableHapticFeedback;
  final int cacheSize; // in MB
  
  const UserPreferences({
    this.defaultPracticeMode,
    this.defaultDuration,
    this.defaultDifficulty,
    this.isDarkMode = false,
    this.locale = 'es',
    this.showOnboarding = true,
    this.recordingVolume = 1.0,
    this.enableAudioFeedback = true,
    this.enableVibration = true,
    this.enableNotifications = true,
    this.enableDailyReminders = false,
    this.dailyReminderHour = 9,
    this.dailyReminderMinute = 0,
    this.allowAnalytics = true,
    this.allowCrashReporting = true,
    this.keepSessionHistory = true,
    this.maxHistoryDays = 365,
    this.enableAnimations = true,
    this.enableHapticFeedback = true,
    this.cacheSize = 100,
  });
  
  /// Create default preferences
  factory UserPreferences.defaults() => const UserPreferences();
  
  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);
  
  /// Create a copy with updated values
  UserPreferences copyWith({
    PracticeMode? defaultPracticeMode,
    SessionDuration? defaultDuration,
    DifficultyLevel? defaultDifficulty,
    bool? isDarkMode,
    String? locale,
    bool? showOnboarding,
    double? recordingVolume,
    bool? enableAudioFeedback,
    bool? enableVibration,
    bool? enableNotifications,
    bool? enableDailyReminders,
    int? dailyReminderHour,
    int? dailyReminderMinute,
    bool? allowAnalytics,
    bool? allowCrashReporting,
    bool? keepSessionHistory,
    int? maxHistoryDays,
    bool? enableAnimations,
    bool? enableHapticFeedback,
    int? cacheSize,
  }) {
    return UserPreferences(
      defaultPracticeMode: defaultPracticeMode ?? this.defaultPracticeMode,
      defaultDuration: defaultDuration ?? this.defaultDuration,
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      locale: locale ?? this.locale,
      showOnboarding: showOnboarding ?? this.showOnboarding,
      recordingVolume: recordingVolume ?? this.recordingVolume,
      enableAudioFeedback: enableAudioFeedback ?? this.enableAudioFeedback,
      enableVibration: enableVibration ?? this.enableVibration,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableDailyReminders: enableDailyReminders ?? this.enableDailyReminders,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
      allowAnalytics: allowAnalytics ?? this.allowAnalytics,
      allowCrashReporting: allowCrashReporting ?? this.allowCrashReporting,
      keepSessionHistory: keepSessionHistory ?? this.keepSessionHistory,
      maxHistoryDays: maxHistoryDays ?? this.maxHistoryDays,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      cacheSize: cacheSize ?? this.cacheSize,
    );
  }
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPreferences &&
          runtimeType == other.runtimeType &&
          defaultPracticeMode == other.defaultPracticeMode &&
          defaultDuration == other.defaultDuration &&
          defaultDifficulty == other.defaultDifficulty &&
          isDarkMode == other.isDarkMode &&
          locale == other.locale &&
          showOnboarding == other.showOnboarding &&
          recordingVolume == other.recordingVolume &&
          enableAudioFeedback == other.enableAudioFeedback &&
          enableVibration == other.enableVibration &&
          enableNotifications == other.enableNotifications &&
          enableDailyReminders == other.enableDailyReminders &&
          dailyReminderHour == other.dailyReminderHour &&
          dailyReminderMinute == other.dailyReminderMinute &&
          allowAnalytics == other.allowAnalytics &&
          allowCrashReporting == other.allowCrashReporting &&
          keepSessionHistory == other.keepSessionHistory &&
          maxHistoryDays == other.maxHistoryDays &&
          enableAnimations == other.enableAnimations &&
          enableHapticFeedback == other.enableHapticFeedback &&
          cacheSize == other.cacheSize;
  
  @override
  int get hashCode =>
      defaultPracticeMode.hashCode ^
      defaultDuration.hashCode ^
      defaultDifficulty.hashCode ^
      isDarkMode.hashCode ^
      locale.hashCode ^
      showOnboarding.hashCode ^
      recordingVolume.hashCode ^
      enableAudioFeedback.hashCode ^
      enableVibration.hashCode ^
      enableNotifications.hashCode ^
      enableDailyReminders.hashCode ^
      dailyReminderHour.hashCode ^
      dailyReminderMinute.hashCode ^
      allowAnalytics.hashCode ^
      allowCrashReporting.hashCode ^
      keepSessionHistory.hashCode ^
      maxHistoryDays.hashCode ^
      enableAnimations.hashCode ^
      enableHapticFeedback.hashCode ^
      cacheSize.hashCode;
  
  @override
  String toString() => 'UserPreferences('
      'defaultPracticeMode: $defaultPracticeMode, '
      'defaultDuration: $defaultDuration, '
      'defaultDifficulty: $defaultDifficulty, '
      'isDarkMode: $isDarkMode, '
      'locale: $locale, '
      'showOnboarding: $showOnboarding)';
}