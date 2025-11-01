import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/logger.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Global error handler for the application
class AppErrorHandler {
  static final AppErrorHandler _instance = AppErrorHandler._internal();
  factory AppErrorHandler() => _instance;
  AppErrorHandler._internal();

  /// Handle errors and show appropriate user feedback
  void handleError(
    Object error,
    StackTrace stackTrace, {
    BuildContext? context,
    String? userMessage,
    bool showSnackBar = true,
  }) {
    Logger.error('Handling error: ${error.runtimeType}', error: error, stackTrace: stackTrace);

    final errorInfo = _categorizeError(error);
    final message = userMessage ?? errorInfo.userMessage;

    if (context != null && showSnackBar) {
      _showErrorSnackBar(context, message, errorInfo.severity);
    }

    // Log error for analytics/crash reporting
    _logErrorForAnalytics(error, stackTrace, errorInfo);
  }

  /// Handle async errors from providers
  void handleAsyncError(
    AsyncError asyncError, {
    BuildContext? context,
    String? userMessage,
    bool showSnackBar = true,
  }) {
    handleError(
      asyncError.error,
      asyncError.stackTrace,
      context: context,
      userMessage: userMessage,
      showSnackBar: showSnackBar,
    );
  }

  /// Show error dialog for critical errors
  void showErrorDialog(
    BuildContext context,
    Object error, {
    String? title,
    String? message,
    VoidCallback? onRetry,
  }) {
    final errorInfo = _categorizeError(error);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title ?? _getErrorTitle(errorInfo.type)),
        content: Text(message ?? errorInfo.userMessage),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Reintentar'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Categorize error and determine appropriate response
  ErrorInfo _categorizeError(Object error) {
    if (error is NetworkException) {
      return ErrorInfo(
        type: ErrorType.network,
        severity: ErrorSeverity.medium,
        userMessage: _getNetworkErrorMessage(error),
        isRetryable: true,
      );
    }
    
    if (error is DatabaseException) {
      return ErrorInfo(
        type: ErrorType.database,
        severity: ErrorSeverity.high,
        userMessage: 'Error al acceder a los datos. Por favor, reinicia la aplicación.',
        isRetryable: false,
      );
    }
    
    if (error is AudioRecordingException) {
      return ErrorInfo(
        type: ErrorType.audio,
        severity: ErrorSeverity.medium,
        userMessage: _getAudioErrorMessage(error),
        isRetryable: true,
      );
    }
    
    if (error is PermissionException) {
      return ErrorInfo(
        type: ErrorType.permission,
        severity: ErrorSeverity.medium,
        userMessage: 'Se requieren permisos para continuar. Por favor, otorga los permisos necesarios.',
        isRetryable: true,
      );
    }
    
    if (error is ValidationException) {
      return ErrorInfo(
        type: ErrorType.validation,
        severity: ErrorSeverity.low,
        userMessage: error.message,
        isRetryable: true,
      );
    }
    
    // Generic error
    return ErrorInfo(
      type: ErrorType.unknown,
      severity: ErrorSeverity.high,
      userMessage: 'Ha ocurrido un error inesperado. Por favor, inténtalo de nuevo.',
      isRetryable: true,
    );
  }

  /// Get network error message based on specific error
  String _getNetworkErrorMessage(NetworkException error) {
    switch (error.type) {
      case NetworkErrorType.noConnection:
        return 'Sin conexión a internet. Verifica tu conexión y vuelve a intentar.';
      case NetworkErrorType.timeout:
        return 'La conexión tardó demasiado. Inténtalo de nuevo.';
      case NetworkErrorType.serverError:
        return 'Error del servidor. Por favor, inténtalo más tarde.';
      case NetworkErrorType.unauthorized:
        return 'Error de autorización. Verifica tu configuración.';
      case NetworkErrorType.rateLimited:
        return 'Demasiadas solicitudes. Espera un momento antes de intentar de nuevo.';
      case NetworkErrorType.unknown:
        return 'Error de conexión. Verifica tu internet e inténtalo de nuevo.';
    }
  }

  /// Get audio error message based on specific error
  String _getAudioErrorMessage(AudioRecordingException error) {
    switch (error.type) {
      case AudioRecordingErrorType.permissionDenied:
        return 'Se requiere permiso de micrófono para grabar audio.';
      case AudioRecordingErrorType.deviceNotAvailable:
        return 'El micrófono no está disponible. Verifica que no esté siendo usado por otra aplicación.';
      case AudioRecordingErrorType.recordingFailed:
        return 'Error al grabar audio. Inténtalo de nuevo.';
      case AudioRecordingErrorType.processingFailed:
        return 'Error al procesar el audio. Inténtalo de nuevo.';
      case AudioRecordingErrorType.unknown:
        return 'Error de audio desconocido. Inténtalo de nuevo.';
    }
  }

  /// Get error title based on error type
  String _getErrorTitle(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return 'Error de Conexión';
      case ErrorType.database:
        return 'Error de Datos';
      case ErrorType.audio:
        return 'Error de Audio';
      case ErrorType.permission:
        return 'Permisos Requeridos';
      case ErrorType.validation:
        return 'Error de Validación';
      case ErrorType.unknown:
        return 'Error';
    }
  }

  /// Show error snack bar
  void _showErrorSnackBar(BuildContext context, String message, ErrorSeverity severity) {
    final color = _getErrorColor(severity);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: color,
        duration: _getSnackBarDuration(severity),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Get error color based on severity
  Color _getErrorColor(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return Colors.orange;
      case ErrorSeverity.medium:
        return Colors.deepOrange;
      case ErrorSeverity.high:
        return Colors.red;
    }
  }

  /// Get snack bar duration based on severity
  Duration _getSnackBarDuration(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return const Duration(seconds: 3);
      case ErrorSeverity.medium:
        return const Duration(seconds: 5);
      case ErrorSeverity.high:
        return const Duration(seconds: 7);
    }
  }

  /// Log error for analytics/crash reporting
  void _logErrorForAnalytics(Object error, StackTrace stackTrace, ErrorInfo errorInfo) {
    // In a real app, this would send to Firebase Crashlytics, Sentry, etc.
    Logger.error(
      'Error logged for analytics: ${errorInfo.type}',
      error: error,
      stackTrace: stackTrace,
      metadata: {
        'errorType': errorInfo.type.toString(),
        'severity': errorInfo.severity.toString(),
        'isRetryable': errorInfo.isRetryable,
        'userMessage': errorInfo.userMessage,
      },
    );
  }
}

/// Error information for categorization
class ErrorInfo {
  final ErrorType type;
  final ErrorSeverity severity;
  final String userMessage;
  final bool isRetryable;

  const ErrorInfo({
    required this.type,
    required this.severity,
    required this.userMessage,
    required this.isRetryable,
  });
}

/// Types of errors
enum ErrorType {
  network,
  database,
  audio,
  permission,
  validation,
  unknown,
}

/// Error severity levels
enum ErrorSeverity {
  low,
  medium,
  high,
}

/// Provider for global error handler
final errorHandlerProvider = Provider<AppErrorHandler>((ref) {
  return AppErrorHandler();
});

/// Extension for easy error handling in widgets
extension ErrorHandlingExtension on WidgetRef {
  void handleError(
    Object error,
    StackTrace stackTrace, {
    BuildContext? context,
    String? userMessage,
    bool showSnackBar = true,
  }) {
    read(errorHandlerProvider).handleError(
      error,
      stackTrace,
      context: context,
      userMessage: userMessage,
      showSnackBar: showSnackBar,
    );
  }

  void handleAsyncError(
    AsyncError asyncError, {
    BuildContext? context,
    String? userMessage,
    bool showSnackBar = true,
  }) {
    read(errorHandlerProvider).handleAsyncError(
      asyncError,
      context: context,
      userMessage: userMessage,
      showSnackBar: showSnackBar,
    );
  }
}