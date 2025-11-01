import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

import '../errors/exceptions.dart';
import '../utils/logger.dart';

/// Service for handling app permissions with user-friendly explanations
class PermissionService {
  static PermissionService? _instance;
  static PermissionService get instance => _instance ??= PermissionService._();
  
  PermissionService._();

  /// Check if microphone permission is granted
  Future<bool> hasMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      Logger.permission('Microphone permission status: $status');
      return status == PermissionStatus.granted;
    } catch (e) {
      Logger.error('Failed to check microphone permission', error: e);
      return false;
    }
  }

  /// Request microphone permission with explanation
  Future<PermissionResult> requestMicrophonePermission() async {
    try {
      Logger.permission('Requesting microphone permission');
      
      final currentStatus = await Permission.microphone.status;
      
      // If already granted, return success
      if (currentStatus == PermissionStatus.granted) {
        return PermissionResult.granted();
      }

      // If permanently denied, guide user to settings
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        return PermissionResult.permanentlyDenied(
          'Microphone access has been permanently denied. Please enable it in your device settings to record audio.',
        );
      }

      // Request permission
      final status = await Permission.microphone.request();
      
      switch (status) {
        case PermissionStatus.granted:
          Logger.permission('Microphone permission granted');
          return PermissionResult.granted();
          
        case PermissionStatus.denied:
          Logger.permission('Microphone permission denied');
          return PermissionResult.denied(
            'Microphone access is required to record your voice for analysis. Please grant permission to continue.',
          );
          
        case PermissionStatus.permanentlyDenied:
          Logger.permission('Microphone permission permanently denied');
          return PermissionResult.permanentlyDenied(
            'Microphone access has been permanently denied. Please enable it in your device settings.',
          );
          
        case PermissionStatus.restricted:
          Logger.permission('Microphone permission restricted');
          return PermissionResult.restricted(
            'Microphone access is restricted on this device.',
          );
          
        default:
          Logger.permission('Microphone permission status unknown: $status');
          return PermissionResult.denied(
            'Unable to determine microphone permission status.',
          );
      }
    } catch (e) {
      Logger.error('Failed to request microphone permission', error: e);
      throw PermissionException(
        'Failed to request microphone permission: ${e.toString()}',
        PermissionType.microphone,
        originalError: e,
      );
    }
  }

  /// Check if storage permission is granted (for older Android versions)
  Future<bool> hasStoragePermission() async {
    try {
      final status = await Permission.storage.status;
      Logger.permission('Storage permission status: $status');
      return status == PermissionStatus.granted;
    } catch (e) {
      Logger.error('Failed to check storage permission', error: e);
      return false;
    }
  }

  /// Request storage permission with explanation
  Future<PermissionResult> requestStoragePermission() async {
    try {
      Logger.permission('Requesting storage permission');
      
      final currentStatus = await Permission.storage.status;
      
      // If already granted, return success
      if (currentStatus == PermissionStatus.granted) {
        return PermissionResult.granted();
      }

      // If permanently denied, guide user to settings
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        return PermissionResult.permanentlyDenied(
          'Storage access has been permanently denied. Please enable it in your device settings to save recordings.',
        );
      }

      // Request permission
      final status = await Permission.storage.request();
      
      switch (status) {
        case PermissionStatus.granted:
          Logger.permission('Storage permission granted');
          return PermissionResult.granted();
          
        case PermissionStatus.denied:
          Logger.permission('Storage permission denied');
          return PermissionResult.denied(
            'Storage access is required to save your practice sessions. Please grant permission to continue.',
          );
          
        case PermissionStatus.permanentlyDenied:
          Logger.permission('Storage permission permanently denied');
          return PermissionResult.permanentlyDenied(
            'Storage access has been permanently denied. Please enable it in your device settings.',
          );
          
        case PermissionStatus.restricted:
          Logger.permission('Storage permission restricted');
          return PermissionResult.restricted(
            'Storage access is restricted on this device.',
          );
          
        default:
          Logger.permission('Storage permission status unknown: $status');
          return PermissionResult.denied(
            'Unable to determine storage permission status.',
          );
      }
    } catch (e) {
      Logger.error('Failed to request storage permission', error: e);
      throw PermissionException(
        'Failed to request storage permission: ${e.toString()}',
        PermissionType.storage,
        originalError: e,
      );
    }
  }

  /// Check if notification permission is granted
  Future<bool> hasNotificationPermission() async {
    try {
      final status = await Permission.notification.status;
      Logger.permission('Notification permission status: $status');
      return status == PermissionStatus.granted;
    } catch (e) {
      Logger.error('Failed to check notification permission', error: e);
      return false;
    }
  }

  /// Request notification permission with explanation
  Future<PermissionResult> requestNotificationPermission() async {
    try {
      Logger.permission('Requesting notification permission');
      
      final currentStatus = await Permission.notification.status;
      
      // If already granted, return success
      if (currentStatus == PermissionStatus.granted) {
        return PermissionResult.granted();
      }

      // If permanently denied, guide user to settings
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        return PermissionResult.permanentlyDenied(
          'Notification access has been permanently denied. Please enable it in your device settings to receive practice reminders.',
        );
      }

      // Request permission
      final status = await Permission.notification.request();
      
      switch (status) {
        case PermissionStatus.granted:
          Logger.permission('Notification permission granted');
          return PermissionResult.granted();
          
        case PermissionStatus.denied:
          Logger.permission('Notification permission denied');
          return PermissionResult.denied(
            'Notification access helps you stay on track with practice reminders.',
          );
          
        case PermissionStatus.permanentlyDenied:
          Logger.permission('Notification permission permanently denied');
          return PermissionResult.permanentlyDenied(
            'Notification access has been permanently denied. Please enable it in your device settings.',
          );
          
        case PermissionStatus.restricted:
          Logger.permission('Notification permission restricted');
          return PermissionResult.restricted(
            'Notification access is restricted on this device.',
          );
          
        default:
          Logger.permission('Notification permission status unknown: $status');
          return PermissionResult.denied(
            'Unable to determine notification permission status.',
          );
      }
    } catch (e) {
      Logger.error('Failed to request notification permission', error: e);
      throw PermissionException(
        'Failed to request notification permission: ${e.toString()}',
        PermissionType.notification,
        originalError: e,
      );
    }
  }

  /// Request all required permissions for the app
  Future<Map<PermissionType, PermissionResult>> requestAllRequiredPermissions() async {
    Logger.permission('Requesting all required permissions');
    
    final results = <PermissionType, PermissionResult>{};
    
    try {
      // Request microphone permission (essential)
      results[PermissionType.microphone] = await requestMicrophonePermission();
      
      // Request storage permission (for older Android versions)
      results[PermissionType.storage] = await requestStoragePermission();
      
      // Request notification permission (optional)
      results[PermissionType.notification] = await requestNotificationPermission();
      
      Logger.permission('All permission requests completed');
      return results;
    } catch (e) {
      Logger.error('Failed to request all permissions', error: e);
      rethrow;
    }
  }

  /// Check if all essential permissions are granted
  Future<bool> hasAllEssentialPermissions() async {
    try {
      final microphoneGranted = await hasMicrophonePermission();
      // Storage permission is only required on older Android versions
      // We'll handle this gracefully in the implementation
      
      Logger.permission('Essential permissions check - Microphone: $microphoneGranted');
      return microphoneGranted;
    } catch (e) {
      Logger.error('Failed to check essential permissions', error: e);
      return false;
    }
  }

  /// Open app settings for manual permission management
  Future<bool> openAppSettings() async {
    try {
      Logger.permission('Opening app settings');
      final opened = await openAppSettings();
      Logger.permission('App settings opened: $opened');
      return opened;
    } catch (e) {
      Logger.error('Failed to open app settings', error: e);
      return false;
    }
  }

  /// Get user-friendly explanation for a permission type
  String getPermissionExplanation(PermissionType type) {
    switch (type) {
      case PermissionType.microphone:
        return 'Oratore needs access to your microphone to record your voice during practice sessions. This allows our AI to analyze your speech and provide personalized feedback to help improve your speaking skills.';
      
      case PermissionType.storage:
        return 'Oratore needs storage access to save your practice sessions and progress data locally on your device. This ensures your data remains private and accessible even when offline.';
      
      case PermissionType.notification:
        return 'Oratore can send you helpful reminders to practice regularly and notifications about your progress. This helps you stay consistent with your speaking practice routine.';
    }
  }

  /// Get user-friendly title for a permission type
  String getPermissionTitle(PermissionType type) {
    switch (type) {
      case PermissionType.microphone:
        return 'Microphone Access';
      case PermissionType.storage:
        return 'Storage Access';
      case PermissionType.notification:
        return 'Notification Access';
    }
  }

  /// Check if a permission is essential for app functionality
  bool isEssentialPermission(PermissionType type) {
    switch (type) {
      case PermissionType.microphone:
        return true; // Cannot record without microphone
      case PermissionType.storage:
        return false; // Can use app-specific storage
      case PermissionType.notification:
        return false; // Optional feature
    }
  }
}

/// Result of a permission request
class PermissionResult {
  final PermissionStatus status;
  final String message;
  final bool canRetry;
  final bool shouldShowRationale;

  const PermissionResult._({
    required this.status,
    required this.message,
    required this.canRetry,
    required this.shouldShowRationale,
  });

  factory PermissionResult.granted() {
    return const PermissionResult._(
      status: PermissionStatus.granted,
      message: 'Permission granted successfully',
      canRetry: false,
      shouldShowRationale: false,
    );
  }

  factory PermissionResult.denied(String message) {
    return PermissionResult._(
      status: PermissionStatus.denied,
      message: message,
      canRetry: true,
      shouldShowRationale: true,
    );
  }

  factory PermissionResult.permanentlyDenied(String message) {
    return PermissionResult._(
      status: PermissionStatus.permanentlyDenied,
      message: message,
      canRetry: false,
      shouldShowRationale: false,
    );
  }

  factory PermissionResult.restricted(String message) {
    return PermissionResult._(
      status: PermissionStatus.restricted,
      message: message,
      canRetry: false,
      shouldShowRationale: false,
    );
  }

  bool get isGranted => status == PermissionStatus.granted;
  bool get isDenied => status == PermissionStatus.denied;
  bool get isPermanentlyDenied => status == PermissionStatus.permanentlyDenied;
  bool get isRestricted => status == PermissionStatus.restricted;

  @override
  String toString() {
    return 'PermissionResult(status: $status, message: $message, canRetry: $canRetry, shouldShowRationale: $shouldShowRationale)';
  }
}