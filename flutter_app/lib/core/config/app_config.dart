import 'package:flutter/foundation.dart';

/// Application configuration for different environments
class AppConfig {
  static const String _geminiApiKeyProd = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AIzaSyDummyGeminiKeyForProductionReplaceMeWithRealKey',
  );
  
  static const String _geminiApiKeyDev = 'AIzaSyDummyGeminiKeyForDevelopmentReplaceMeWithRealKey';
  
  /// Get the appropriate Gemini API key based on build mode
  static String get geminiApiKey {
    if (kReleaseMode) {
      return _geminiApiKeyProd;
    } else {
      return _geminiApiKeyDev;
    }
  }
  
  /// Firebase project configuration
  static const String firebaseProjectId = 'oratore-production';
  static const String firebaseStorageBucket = 'oratore-production.appspot.com';
  
  /// App configuration
  static const String appName = 'Oratore';
  static const String appVersion = '1.0.0';
  static const int appBuildNumber = 1;
  
  /// API configuration
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  
  /// Audio configuration
  static const int audioSampleRate = 44100;
  static const int audioBitRate = 128000;
  static const String audioFormat = 'aac';
  
  /// Database configuration
  static const String databaseName = 'oratore.db';
  static const int databaseVersion = 1;
  
  /// Cache configuration
  static const Duration cacheExpiration = Duration(hours: 24);
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  /// Performance configuration
  static const int maxConcurrentRequests = 3;
  static const Duration backgroundTaskTimeout = Duration(minutes: 5);
  
  /// Feature flags
  static const bool enableCrashReporting = true;
  static const bool enableAnalytics = true;
  static const bool enablePerformanceMonitoring = true;
  static const bool enableOfflineMode = true;
  
  /// Debug configuration
  static bool get isDebugMode => kDebugMode;
  static bool get isReleaseMode => kReleaseMode;
  static bool get isProfileMode => kProfileMode;
  
  /// Validate configuration
  static bool validateConfig() {
    // Check if API key is properly configured
    if (geminiApiKey.contains('Dummy') || geminiApiKey.isEmpty) {
      if (kReleaseMode) {
        throw StateError('Production Gemini API key not configured');
      }
      return false;
    }
    
    return true;
  }
  
  /// Get environment-specific configuration
  static Map<String, dynamic> getEnvironmentConfig() {
    return {
      'environment': kReleaseMode ? 'production' : 'development',
      'debug_mode': isDebugMode,
      'api_key_configured': !geminiApiKey.contains('Dummy'),
      'firebase_project': firebaseProjectId,
      'app_version': appVersion,
      'build_number': appBuildNumber,
    };
  }
}