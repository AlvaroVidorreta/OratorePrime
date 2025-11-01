// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    UserPreferences(
      defaultPracticeMode: $enumDecodeNullable(
          _$PracticeModeEnumMap, json['defaultPracticeMode']),
      defaultDuration: $enumDecodeNullable(
          _$SessionDurationEnumMap, json['defaultDuration']),
      defaultDifficulty: $enumDecodeNullable(
          _$DifficultyLevelEnumMap, json['defaultDifficulty']),
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      locale: json['locale'] as String? ?? 'es',
      showOnboarding: json['showOnboarding'] as bool? ?? true,
      recordingVolume: (json['recordingVolume'] as num?)?.toDouble() ?? 1.0,
      enableAudioFeedback: json['enableAudioFeedback'] as bool? ?? true,
      enableVibration: json['enableVibration'] as bool? ?? true,
      enableNotifications: json['enableNotifications'] as bool? ?? true,
      enableDailyReminders: json['enableDailyReminders'] as bool? ?? false,
      dailyReminderHour: (json['dailyReminderHour'] as num?)?.toInt() ?? 9,
      dailyReminderMinute: (json['dailyReminderMinute'] as num?)?.toInt() ?? 0,
      allowAnalytics: json['allowAnalytics'] as bool? ?? true,
      allowCrashReporting: json['allowCrashReporting'] as bool? ?? true,
      keepSessionHistory: json['keepSessionHistory'] as bool? ?? true,
      maxHistoryDays: (json['maxHistoryDays'] as num?)?.toInt() ?? 365,
      enableAnimations: json['enableAnimations'] as bool? ?? true,
      enableHapticFeedback: json['enableHapticFeedback'] as bool? ?? true,
      cacheSize: (json['cacheSize'] as num?)?.toInt() ?? 100,
    );

Map<String, dynamic> _$UserPreferencesToJson(UserPreferences instance) =>
    <String, dynamic>{
      'defaultPracticeMode': instance.defaultPracticeMode,
      'defaultDuration': instance.defaultDuration,
      'defaultDifficulty': instance.defaultDifficulty,
      'isDarkMode': instance.isDarkMode,
      'locale': instance.locale,
      'showOnboarding': instance.showOnboarding,
      'recordingVolume': instance.recordingVolume,
      'enableAudioFeedback': instance.enableAudioFeedback,
      'enableVibration': instance.enableVibration,
      'enableNotifications': instance.enableNotifications,
      'enableDailyReminders': instance.enableDailyReminders,
      'dailyReminderHour': instance.dailyReminderHour,
      'dailyReminderMinute': instance.dailyReminderMinute,
      'allowAnalytics': instance.allowAnalytics,
      'allowCrashReporting': instance.allowCrashReporting,
      'keepSessionHistory': instance.keepSessionHistory,
      'maxHistoryDays': instance.maxHistoryDays,
      'enableAnimations': instance.enableAnimations,
      'enableHapticFeedback': instance.enableHapticFeedback,
      'cacheSize': instance.cacheSize,
    };

const _$PracticeModeEnumMap = {
  PracticeMode.free: 'free',
  PracticeMode.random: 'random',
  PracticeMode.bullet: 'bullet',
  PracticeMode.debate: 'debate',
  PracticeMode.explanation: 'explanation',
};

const _$SessionDurationEnumMap = {
  SessionDuration.short: 'short',
  SessionDuration.medium: 'medium',
  SessionDuration.long: 'long',
};

const _$DifficultyLevelEnumMap = {
  DifficultyLevel.relaxed: 'relaxed',
  DifficultyLevel.moderate: 'moderate',
  DifficultyLevel.demanding: 'demanding',
};
