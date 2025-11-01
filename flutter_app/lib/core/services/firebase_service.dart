import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Service for managing Firebase integration including crash reporting,
/// analytics, and performance monitoring
class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();
  
  FirebaseService._();
  
  FirebaseAnalytics? _analytics;
  FirebaseCrashlytics? _crashlytics;
  FirebasePerformance? _performance;
  
  bool _isInitialized = false;
  
  /// Initialize Firebase services
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize Firebase Core
      await Firebase.initializeApp();
      
      // Initialize Crashlytics
      _crashlytics = FirebaseCrashlytics.instance;
      
      // Enable crash collection in release mode
      if (kReleaseMode) {
        await _crashlytics!.setCrashlyticsCollectionEnabled(true);
      }
      
      // Set up automatic crash reporting
      FlutterError.onError = (errorDetails) {
        _crashlytics!.recordFlutterFatalError(errorDetails);
      };
      
      // Handle async errors
      PlatformDispatcher.instance.onError = (error, stack) {
        _crashlytics!.recordError(error, stack, fatal: true);
        return true;
      };
      
      // Initialize Analytics
      _analytics = FirebaseAnalytics.instance;
      
      // Initialize Performance Monitoring
      _performance = FirebasePerformance.instance;
      
      _isInitialized = true;
      
      // Log successful initialization
      await logEvent('firebase_initialized', parameters: {
        'platform': Platform.operatingSystem,
        'version': '1.0.0',
      });
      
    } catch (e, stackTrace) {
      // If Firebase initialization fails, continue without it
      debugPrint('Firebase initialization failed: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }
  
  /// Log an analytics event
  Future<void> logEvent(
    String name, {
    Map<String, Object?>? parameters,
  }) async {
    if (!_isInitialized || _analytics == null) return;
    
    try {
      await _analytics!.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      debugPrint('Failed to log analytics event: $e');
    }
  }
  
  /// Set user properties for analytics
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    if (!_isInitialized || _analytics == null) return;
    
    try {
      await _analytics!.setUserProperty(
        name: name,
        value: value,
      );
    } catch (e) {
      debugPrint('Failed to set user property: $e');
    }
  }
  
  /// Set user ID for analytics
  Future<void> setUserId(String? userId) async {
    if (!_isInitialized || _analytics == null) return;
    
    try {
      await _analytics!.setUserId(id: userId);
    } catch (e) {
      debugPrint('Failed to set user ID: $e');
    }
  }
  
  /// Log a custom error to Crashlytics
  Future<void> logError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!_isInitialized || _crashlytics == null) return;
    
    try {
      await _crashlytics!.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
      );
    } catch (e) {
      debugPrint('Failed to log error to Crashlytics: $e');
    }
  }
  
  /// Set custom key-value pairs for crash reports
  Future<void> setCrashKey(String key, Object value) async {
    if (!_isInitialized || _crashlytics == null) return;
    
    try {
      await _crashlytics!.setCustomKey(key, value);
    } catch (e) {
      debugPrint('Failed to set crash key: $e');
    }
  }
  
  /// Set user identifier for crash reports
  Future<void> setCrashUserId(String userId) async {
    if (!_isInitialized || _crashlytics == null) return;
    
    try {
      await _crashlytics!.setUserIdentifier(userId);
    } catch (e) {
      debugPrint('Failed to set crash user ID: $e');
    }
  }
  
  /// Start a performance trace
  Trace? startTrace(String name) {
    if (!_isInitialized || _performance == null) return null;
    
    try {
      return _performance!.newTrace(name);
    } catch (e) {
      debugPrint('Failed to start performance trace: $e');
      return null;
    }
  }
  
  /// Log practice session events
  Future<void> logPracticeSession({
    required String mode,
    required String difficulty,
    required int durationSeconds,
    required double score,
  }) async {
    await logEvent('practice_session_completed', parameters: {
      'practice_mode': mode,
      'difficulty_level': difficulty,
      'duration_seconds': durationSeconds,
      'overall_score': score,
    });
  }
  
  /// Log AI analysis events
  Future<void> logAiAnalysis({
    required String mode,
    required int processingTimeMs,
    required bool success,
  }) async {
    await logEvent('ai_analysis_completed', parameters: {
      'practice_mode': mode,
      'processing_time_ms': processingTimeMs,
      'analysis_success': success,
    });
  }
  
  /// Log app lifecycle events
  Future<void> logAppLifecycle(String event) async {
    await logEvent('app_lifecycle', parameters: {
      'event': event,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }
  
  /// Log feature usage
  Future<void> logFeatureUsage(String feature) async {
    await logEvent('feature_used', parameters: {
      'feature_name': feature,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }
  
  /// Check if Firebase is initialized and available
  bool get isAvailable => _isInitialized;
  
  /// Get Firebase Analytics instance
  FirebaseAnalytics? get analytics => _analytics;
  
  /// Get Firebase Crashlytics instance
  FirebaseCrashlytics? get crashlytics => _crashlytics;
  
  /// Get Firebase Performance instance
  FirebasePerformance? get performance => _performance;
}

/// Extension for easy Firebase logging in widgets
extension FirebaseLogging on State {
  Future<void> logScreenView(String screenName) async {
    await FirebaseService.instance.logEvent('screen_view', parameters: {
      'screen_name': screenName,
      'screen_class': runtimeType.toString(),
    });
  }
  
  Future<void> logButtonTap(String buttonName) async {
    await FirebaseService.instance.logEvent('button_tap', parameters: {
      'button_name': buttonName,
      'screen_class': runtimeType.toString(),
    });
  }
}