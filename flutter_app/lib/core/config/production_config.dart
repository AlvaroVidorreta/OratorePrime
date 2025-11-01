import 'package:flutter/foundation.dart';

/// Production configuration for the Oratore app
/// This file contains environment-specific settings for production builds
class ProductionConfig {
  // Private constructor to prevent instantiation
  ProductionConfig._();
  
  /// App configuration
  static const String appName = 'Oratore';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;
  
  /// Bundle/Package identifiers
  static const String androidPackageName = 'com.oratore.app';
  static const String iosBundle = 'com.oratore.app';
  
  /// API Configuration
  static const String geminiApiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  
  /// Firebase Configuration
  static const String firebaseProjectId = 'oratore-app';
  static const bool crashlyticsEnabled = true;
  static const bool analyticsEnabled = true;
  static const bool performanceMonitoringEnabled = true;
  
  /// Security Configuration
  static const bool certificatePinningEnabled = true;
  static const bool allowHttpTraffic = false;
  static const bool debugLoggingEnabled = false;
  
  /// Audio Configuration
  static const int audioSampleRate = 44100;
  static const int audioBitRate = 128000;
  static const String audioFormat = 'aac';
  static const Duration maxRecordingDuration = Duration(minutes: 15);
  
  /// Storage Configuration
  static const String databaseName = 'oratore.db';
  static const int databaseVersion = 1;
  static const bool encryptLocalData = true;
  
  /// Performance Configuration
  static const Duration cacheExpiration = Duration(hours: 24);
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  static const bool enableImageCompression = true;
  
  /// Feature Flags
  static const bool offlineModeEnabled = true;
  static const bool cloudSyncEnabled = false;
  static const bool socialSharingEnabled = false;
  static const bool premiumFeaturesEnabled = false;
  
  /// Analytics Events
  static const Map<String, String> analyticsEvents = {
    'app_opened': 'app_opened',
    'practice_started': 'practice_started',
    'practice_completed': 'practice_completed',
    'ai_analysis_requested': 'ai_analysis_requested',
    'session_saved': 'session_saved',
    'settings_changed': 'settings_changed',
    'error_occurred': 'error_occurred',
  };
  
  /// Error Reporting Configuration
  static const bool reportNonFatalErrors = true;
  static const bool reportPerformanceIssues = true;
  static const double crashReportingSampleRate = 1.0; // 100% in production
  
  /// Privacy Configuration
  static const bool respectDoNotTrack = true;
  static const bool anonymizeUserData = true;
  static const Duration dataRetentionPeriod = Duration(days: 365);
  
  /// App Store Configuration
  static const Map<String, dynamic> appStoreConfig = {
    'category': 'Education',
    'contentRating': '4+',
    'supportedLanguages': ['en', 'es'],
    'minimumOsVersion': {
      'android': '5.0', // API 21
      'ios': '12.0',
    },
  };
  
  /// Build Configuration
  static const Map<String, dynamic> buildConfig = {
    'minifyEnabled': true,
    'shrinkResources': true,
    'obfuscationEnabled': true,
    'treeShakingEnabled': true,
    'splitDebugInfo': true,
  };
  
  /// Network Configuration
  static const Map<String, String> networkHeaders = {
    'User-Agent': 'Oratore/1.0.0 (Flutter)',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
  
  /// Validation helpers
  static bool get isProduction => kReleaseMode;
  static bool get isDevelopment => kDebugMode;
  static bool get isProfile => kProfileMode;
  
  /// Get environment-specific configuration
  static Map<String, dynamic> getEnvironmentConfig() {
    return {
      'environment': isProduction ? 'production' : (isDevelopment ? 'development' : 'profile'),
      'appName': appName,
      'version': appVersion,
      'buildNumber': buildNumber,
      'debugMode': isDevelopment,
      'crashlyticsEnabled': crashlyticsEnabled && isProduction,
      'analyticsEnabled': analyticsEnabled && isProduction,
      'debugLogging': debugLoggingEnabled || isDevelopment,
    };
  }
  
  /// Get API configuration
  static Map<String, dynamic> getApiConfig() {
    return {
      'baseUrl': geminiApiBaseUrl,
      'timeout': apiTimeout.inMilliseconds,
      'maxRetries': maxRetryAttempts,
      'headers': networkHeaders,
      'certificatePinning': certificatePinningEnabled && isProduction,
    };
  }
  
  /// Get security configuration
  static Map<String, dynamic> getSecurityConfig() {
    return {
      'allowHttp': allowHttpTraffic || isDevelopment,
      'certificatePinning': certificatePinningEnabled && isProduction,
      'encryptLocalData': encryptLocalData,
      'anonymizeData': anonymizeUserData,
    };
  }
  
  /// Get feature flags
  static Map<String, bool> getFeatureFlags() {
    return {
      'offlineMode': offlineModeEnabled,
      'cloudSync': cloudSyncEnabled,
      'socialSharing': socialSharingEnabled,
      'premiumFeatures': premiumFeaturesEnabled,
      'crashReporting': crashlyticsEnabled && isProduction,
      'analytics': analyticsEnabled && isProduction,
      'performanceMonitoring': performanceMonitoringEnabled && isProduction,
    };
  }
  
  /// Validate configuration
  static bool validateConfig() {
    // Basic validation checks
    if (appName.isEmpty || appVersion.isEmpty) return false;
    if (androidPackageName.isEmpty || iosBundle.isEmpty) return false;
    if (geminiApiBaseUrl.isEmpty) return false;
    if (buildNumber <= 0) return false;
    
    return true;
  }
  
  /// Get configuration summary for debugging
  static Map<String, dynamic> getConfigSummary() {
    return {
      'app': {
        'name': appName,
        'version': appVersion,
        'build': buildNumber,
        'environment': isProduction ? 'production' : (isDevelopment ? 'development' : 'profile'),
      },
      'features': getFeatureFlags(),
      'security': {
        'httpsOnly': !allowHttpTraffic,
        'encryptedStorage': encryptLocalData,
        'certificatePinning': certificatePinningEnabled,
      },
      'monitoring': {
        'crashlytics': crashlyticsEnabled && isProduction,
        'analytics': analyticsEnabled && isProduction,
        'performance': performanceMonitoringEnabled && isProduction,
      },
    };
  }
}