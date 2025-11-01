import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Logger utility for consistent logging throughout the app
class Logger {
  static const String _appName = 'Oratore';

  /// Log debug messages (only in debug mode)
  static void debug(String message, {String? tag, Object? error}) {
    if (kDebugMode) {
      final logTag = tag ?? 'DEBUG';
      developer.log(
        message,
        name: '$_appName:$logTag',
        error: error,
        level: 500, // Debug level
      );
    }
  }

  /// Log info messages
  static void info(String message, {String? tag}) {
    final logTag = tag ?? 'INFO';
    developer.log(
      message,
      name: '$_appName:$logTag',
      level: 800, // Info level
    );
  }

  /// Log warning messages
  static void warning(String message, {String? tag, Object? error}) {
    final logTag = tag ?? 'WARNING';
    developer.log(
      message,
      name: '$_appName:$logTag',
      error: error,
      level: 900, // Warning level
    );
  }

  /// Log error messages
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    final logTag = tag ?? 'ERROR';
    developer.log(
      message,
      name: '$_appName:$logTag',
      error: error,
      stackTrace: stackTrace,
      level: 1000, // Error level
    );
  }

  /// Log network requests
  static void network(String message, {String? method, String? url}) {
    if (kDebugMode) {
      final prefix = method != null && url != null ? '[$method] $url' : '';
      developer.log(
        '$prefix $message',
        name: '$_appName:NETWORK',
        level: 500,
      );
    }
  }

  /// Log audio recording events
  static void audio(String message, {String? event}) {
    if (kDebugMode) {
      final prefix = event != null ? '[$event]' : '';
      developer.log(
        '$prefix $message',
        name: '$_appName:AUDIO',
        level: 500,
      );
    }
  }

  /// Log database operations
  static void database(String message, {String? operation}) {
    if (kDebugMode) {
      final prefix = operation != null ? '[$operation]' : '';
      developer.log(
        '$prefix $message',
        name: '$_appName:DATABASE',
        level: 500,
      );
    }
  }

  /// Log AI analysis events
  static void ai(String message, {String? operation}) {
    if (kDebugMode) {
      final prefix = operation != null ? '[$operation]' : '';
      developer.log(
        '$prefix $message',
        name: '$_appName:AI',
        level: 500,
      );
    }
  }

  /// Log permission events
  static void permission(String message, {String? type}) {
    if (kDebugMode) {
      final prefix = type != null ? '[$type]' : '';
      developer.log(
        '$prefix $message',
        name: '$_appName:PERMISSION',
        level: 500,
      );
    }
  }
}