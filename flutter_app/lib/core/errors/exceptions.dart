/// Base exception class for all custom exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException(
    this.message, {
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException: $message';
}

/// Network related exceptions
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'NetworkException: $message';
}

/// API related exceptions
class ApiException extends AppException {
  final int? statusCode;

  const ApiException(
    super.message, {
    this.statusCode,
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

/// Audio recording related exceptions
class AudioRecordingException extends AppException {
  final AudioRecordingErrorType type;

  const AudioRecordingException(
    super.message,
    this.type, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'AudioRecordingException: $message (Type: $type)';
}

enum AudioRecordingErrorType {
  permissionDenied,
  deviceNotAvailable,
  recordingFailed,
  processingFailed,
  invalidFormat,
}

/// Database related exceptions
class DatabaseException extends AppException {
  const DatabaseException(
    super.message, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'DatabaseException: $message';
}

/// Cache related exceptions
class CacheException extends AppException {
  const CacheException(
    super.message, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'CacheException: $message';
}

/// Validation related exceptions
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException(
    super.message, {
    this.fieldErrors,
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'ValidationException: $message';
}

/// AI Analysis related exceptions
class AiAnalysisException extends AppException {
  final AiAnalysisErrorType type;

  const AiAnalysisException(
    super.message,
    this.type, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'AiAnalysisException: $message (Type: $type)';
}

enum AiAnalysisErrorType {
  transcriptionFailed,
  analysisFailed,
  invalidResponse,
  quotaExceeded,
  serviceUnavailable,
}

/// Permission related exceptions
class PermissionException extends AppException {
  final PermissionType type;

  const PermissionException(
    super.message,
    this.type, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'PermissionException: $message (Type: $type)';
}

enum PermissionType {
  microphone,
  storage,
  notification,
}

/// Platform specific exceptions
class PlatformException extends AppException {
  final String platform;

  const PlatformException(
    super.message,
    this.platform, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'PlatformException: $message (Platform: $platform)';
}

/// Session management exceptions
class SessionException extends AppException {
  final SessionErrorType type;

  const SessionException(
    super.message,
    this.type, {
    super.code,
    super.originalError,
  });

  @override
  String toString() => 'SessionException: $message (Type: $type)';
}

enum SessionErrorType {
  invalidData,
  saveFailed,
  loadFailed,
  deleteFailed,
  corruptedData,
}