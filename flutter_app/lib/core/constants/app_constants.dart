class AppConstants {
  // App Information
  static const String appName = 'Oratore';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-powered voice training and rhetoric improvement';
  
  // API Configuration
  static const String geminiApiUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Audio Configuration
  static const int sampleRate = 44100;
  static const int bitRate = 128000;
  static const String audioFormat = 'aac';
  static const int audioChannels = 1; // Mono for speech
  static const int maxRecordingSize = 50 * 1024 * 1024; // 50MB
  static const int minRecordingSize = 1024; // 1KB
  
  // Practice Session Configuration
  static const List<int> practiceDurations = [3, 5, 10]; // minutes
  static const List<String> practiceModes = ['free', 'random', 'bullet', 'debate', 'explanation'];
  static const List<String> difficultyLevels = ['relaxed', 'moderate', 'demanding'];
  static const int maxSessionsToStore = 100;
  static const int maxTopicLength = 100;
  static const int minTopicLength = 3;
  
  // Scoring Configuration
  static const int maxScore = 100;
  static const int minScore = 0;
  static const int excellentThreshold = 90;
  static const int goodThreshold = 80;
  static const int fairThreshold = 70;
  static const int improvementThreshold = 60;
  
  // Database Configuration
  static const String databaseName = 'oratore.db';
  static const int databaseVersion = 1;
  static const String sessionsTableName = 'practice_sessions';
  static const String preferencesTableName = 'user_preferences';
  
  // Shared Preferences Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyDefaultDifficulty = 'default_difficulty';
  static const String keyDefaultDuration = 'default_duration';
  static const String keyLastPracticeMode = 'last_practice_mode';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyFirstLaunch = 'first_launch';
  static const String keyAnalyticsEnabled = 'analytics_enabled';
  
  // UI Configuration
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  static const double defaultElevation = 2.0;
  static const double highElevation = 8.0;
  
  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again';
  static const String audioPermissionErrorMessage = 'Microphone permission is required to record audio';
  static const String audioRecordingErrorMessage = 'Failed to record audio. Please try again';
  static const String analysisErrorMessage = 'Failed to analyze your speech. Please try again';
  static const String storageErrorMessage = 'Failed to save session data';
  
  // Success Messages
  static const String sessionSavedMessage = 'Practice session saved successfully';
  static const String sessionDeletedMessage = 'Session deleted successfully';
  static const String settingsSavedMessage = 'Settings saved successfully';
}