import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'logger.dart';

/// Debug utilities for development and testing
class DebugUtils {
  /// Print app information for debugging
  static void printAppInfo() {
    if (kDebugMode) {
      Logger.debug('App running in debug mode');
      Logger.debug('Platform: ${defaultTargetPlatform.name}');
      Logger.debug('Is web: ${kIsWeb}');
      Logger.debug('Is profile mode: ${kProfileMode}');
      Logger.debug('Is release mode: ${kReleaseMode}');
    }
  }

  /// Print device information
  static void printDeviceInfo() {
    if (kDebugMode) {
      Logger.debug('Target platform: ${defaultTargetPlatform.name}');
      Logger.debug('Is mobile: ${_isMobile()}');
      Logger.debug('Is desktop: ${_isDesktop()}');
    }
  }

  /// Check if running on mobile platform
  static bool _isMobile() {
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Check if running on desktop platform
  static bool _isDesktop() {
    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  /// Simulate haptic feedback for testing
  static void testHapticFeedback() {
    if (kDebugMode) {
      HapticFeedback.lightImpact();
      Logger.debug('Haptic feedback triggered');
    }
  }

  /// Print memory usage information
  static void printMemoryInfo() {
    if (kDebugMode) {
      // This is a placeholder - actual memory info would require platform channels
      Logger.debug('Memory info requested (requires platform implementation)');
    }
  }

  /// Print performance timing
  static void printPerformanceTiming(String operation, Duration duration) {
    if (kDebugMode) {
      Logger.debug('Performance: $operation took ${duration.inMilliseconds}ms');
    }
  }

  /// Measure and log execution time of a function
  static Future<T> measureExecutionTime<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    if (kDebugMode) {
      final stopwatch = Stopwatch()..start();
      try {
        final result = await operation();
        stopwatch.stop();
        printPerformanceTiming(operationName, stopwatch.elapsed);
        return result;
      } catch (e) {
        stopwatch.stop();
        Logger.error('$operationName failed after ${stopwatch.elapsed.inMilliseconds}ms', error: e);
        rethrow;
      }
    } else {
      return await operation();
    }
  }

  /// Create a debug banner widget overlay
  static Widget? createDebugBanner() {
    if (kDebugMode) {
      return null; // Could return a custom debug overlay widget
    }
    return null;
  }
}