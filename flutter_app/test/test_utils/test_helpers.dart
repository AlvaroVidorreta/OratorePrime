import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:oratore/core/services/app_service_locator.dart';
import 'package:oratore/core/utils/logger.dart';

/// Test utilities and helpers
class TestHelpers {
  static bool _initialized = false;

  /// Initialize test environment
  static Future<void> initializeTestEnvironment() async {
    if (_initialized) return;

    TestWidgetsFlutterBinding.ensureInitialized();

    // Initialize logger for tests
    Logger.initialize(logLevel: LogLevel.debug);

    // Set up method channel mocks
    _setupMethodChannelMocks();

    // Initialize app services with test configuration
    await _initializeTestServices();

    _initialized = true;
  }

  /// Set up method channel mocks for testing
  static void _setupMethodChannelMocks() {
    // Mock audio recording
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter_sound'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'startRecorder':
            return {'status': 'success'};
          case 'stopRecorder':
            return {'status': 'success', 'url': 'test_audio_data'};
          case 'pauseRecorder':
            return {'status': 'success'};
          case 'resumeRecorder':
            return {'status': 'success'};
          case 'isRecording':
            return false;
          default:
            return null;
        }
      },
    );

    // Mock permissions
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'checkPermissionStatus':
            return 1; // PermissionStatus.granted
          case 'requestPermissions':
            return {0: 1}; // Permission.microphone: PermissionStatus.granted
          default:
            return null;
        }
      },
    );

    // Mock shared preferences
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getAll':
            return <String, dynamic>{};
          case 'setString':
          case 'setBool':
          case 'setInt':
          case 'setDouble':
          case 'setStringList':
            return true;
          case 'remove':
          case 'clear':
            return true;
          default:
            return null;
        }
      },
    );

    // Mock sqflite
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.tekartik.sqflite'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'openDatabase':
            return 1; // Database ID
          case 'execute':
          case 'insert':
          case 'update':
          case 'delete':
            return 1;
          case 'query':
            return <Map<String, dynamic>>[];
          case 'closeDatabase':
            return null;
          default:
            return null;
        }
      },
    );

    // Mock connectivity
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/connectivity'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'check':
            return 'wifi';
          default:
            return null;
        }
      },
    );
  }

  /// Initialize test services
  static Future<void> _initializeTestServices() async {
    try {
      // Initialize app service locator with test configuration
      await AppServiceLocator().initialize();
    } catch (e) {
      // Ignore initialization errors in tests
      Logger.warning('Test service initialization warning: $e');
    }
  }

  /// Create test practice session data
  static Map<String, dynamic> createTestSessionData({
    String? id,
    String? mode,
    int? duration,
    String? difficulty,
    String? topic,
    String? transcript,
    Map<String, dynamic>? feedback,
  }) {
    return {
      'id': id ?? 'test_session_${DateTime.now().millisecondsSinceEpoch}',
      'mode': mode ?? 'free',
      'duration': duration ?? 300,
      'difficulty': difficulty ?? 'moderate',
      'topic': topic ?? 'Test topic',
      'transcript': transcript ?? 'Test transcript content',
      'feedback_json': feedback != null ? feedback : _createTestFeedback(),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Create test feedback data
  static Map<String, dynamic> _createTestFeedback() {
    return {
      'overallScore': 85,
      'structure': {
        'score': 80,
        'feedback': 'Good structure overall',
        'suggestions': ['Add more transitions'],
      },
      'clarity': {
        'score': 90,
        'feedback': 'Very clear speech',
        'suggestions': ['Maintain this clarity'],
      },
      'fluency': {
        'score': 85,
        'feedback': 'Good fluency with minor pauses',
        'suggestions': ['Reduce filler words'],
      },
      'fillerWords': {
        'count': 3,
        'types': ['um', 'uh'],
        'frequency': 0.1,
      },
      'pauses': {
        'count': 5,
        'averageDuration': 1.2,
        'longestPause': 2.5,
      },
      'suggestions': [
        'Practice with a timer to improve pacing',
        'Work on reducing filler words',
        'Add more vocal variety',
      ],
    };
  }

  /// Wait for async operations to complete
  static Future<void> waitForAsync([Duration? timeout]) async {
    await Future.delayed(timeout ?? const Duration(milliseconds: 100));
  }

  /// Pump and settle with timeout
  static Future<void> pumpAndSettleWithTimeout(
    WidgetTester tester, [
    Duration? timeout,
  ]) async {
    await tester.pumpAndSettle(timeout ?? const Duration(seconds: 10));
  }

  /// Create test completer for async operations
  static Completer<T> createTestCompleter<T>() {
    return Completer<T>();
  }

  /// Simulate network delay
  static Future<void> simulateNetworkDelay([Duration? delay]) async {
    await Future.delayed(delay ?? const Duration(milliseconds: 500));
  }

  /// Simulate processing delay
  static Future<void> simulateProcessingDelay([Duration? delay]) async {
    await Future.delayed(delay ?? const Duration(seconds: 2));
  }

  /// Clean up test environment
  static Future<void> cleanupTestEnvironment() async {
    try {
      await AppServiceLocator().dispose();
    } catch (e) {
      Logger.warning('Test cleanup warning: $e');
    }
  }

  /// Verify widget exists with timeout
  static Future<void> verifyWidgetExists(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final endTime = DateTime.now().add(timeout);
    
    while (DateTime.now().isBefore(endTime)) {
      await tester.pump(const Duration(milliseconds: 100));
      
      if (finder.evaluate().isNotEmpty) {
        return;
      }
    }
    
    throw TestFailure('Widget not found within timeout: $finder');
  }

  /// Verify widget does not exist
  static void verifyWidgetDoesNotExist(Finder finder) {
    expect(finder, findsNothing);
  }

  /// Get test database path
  static String getTestDatabasePath() {
    return ':memory:'; // In-memory database for tests
  }

  /// Create test user preferences
  static Map<String, dynamic> createTestUserPreferences() {
    return {
      'themeMode': 'system',
      'defaultPracticeMode': 'free',
      'defaultSessionDuration': 'medium',
      'defaultDifficultyLevel': 'moderate',
      'notificationsEnabled': true,
      'analyticsEnabled': false,
    };
  }

  /// Simulate app lifecycle state change
  static Future<void> simulateAppLifecycleChange(
    WidgetTester tester,
    AppLifecycleState state,
  ) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/lifecycle',
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('AppLifecycleState.${state.name}'),
      ),
      (data) {},
    );
    await tester.pumpAndSettle();
  }

  /// Create test error
  static Exception createTestError([String? message]) {
    return Exception(message ?? 'Test error');
  }

  /// Create test timeout error
  static TimeoutException createTestTimeoutError([String? message]) {
    return TimeoutException(
      message ?? 'Test timeout',
      const Duration(seconds: 5),
    );
  }
}