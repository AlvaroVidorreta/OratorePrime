import 'package:equatable/equatable.dart';

/// Base failure class for error handling in the domain layer
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Network related failures
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

/// Server related failures
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure(super.message, {this.statusCode, super.code});

  @override
  List<Object?> get props => [message, code, statusCode];
}

/// Audio recording related failures
class AudioRecordingFailure extends Failure {
  const AudioRecordingFailure(super.message, {super.code});
}

/// Database related failures
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code});
}

/// Cache related failures
class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}

/// Validation related failures
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure(super.message, {this.fieldErrors, super.code});

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

/// AI Analysis related failures
class AiAnalysisFailure extends Failure {
  const AiAnalysisFailure(super.message, {super.code});
}

/// Permission related failures
class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.code});
}

/// Platform specific failures
class PlatformFailure extends Failure {
  const PlatformFailure(super.message, {super.code});
}

/// Session management failures
class SessionFailure extends Failure {
  const SessionFailure(super.message, {super.code});
}