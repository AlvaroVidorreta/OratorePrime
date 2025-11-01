import 'package:dio/dio.dart';
import '../utils/logger.dart';
import '../../shared/models/practice_session.dart';
import '../../shared/models/analysis_result.dart';

/// API service for communicating with the Express.js backend
class ApiService {
  static const String _defaultBaseUrl = 'http://localhost:5000';
  static const Duration _connectTimeout = Duration(seconds: 30);
  static const Duration _receiveTimeout = Duration(seconds: 120); // Longer for audio analysis
  static const Duration _sendTimeout = Duration(seconds: 120);

  late final Dio _dio;
  final String baseUrl;

  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? _defaultBaseUrl {
    _dio = Dio(BaseOptions(
      baseUrl: this.baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      sendTimeout: _sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'X-Mobile-App': 'true', // Identify as Flutter app
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        Logger.info('API Request: ${options.method} ${options.path}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        Logger.info('API Response: ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (error, handler) {
        Logger.error('API Error: ${error.message}');
        if (error.response != null) {
          Logger.error('Error response: ${error.response?.data}');
        }
        handler.next(error);
      },
    ));
  }

  /// Check server health
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _dio.get('/api/health');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Analyze practice session audio
  Future<AnalysisResult> analyzePractice({
    required String mode,
    required String duration,
    required String difficulty,
    String? topic,
    required String audioData,
  }) async {
    try {
      final response = await _dio.post(
        '/api/practice/analyze',
        data: {
          'mode': mode,
          'duration': duration,
          'difficulty': difficulty,
          if (topic != null) 'topic': topic,
          'audioData': audioData,
        },
      );

      return AnalysisResult.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all practice sessions
  Future<List<PracticeSession>> getAllSessions() async {
    try {
      final response = await _dio.get('/api/practice/sessions');
      final List<dynamic> data = response.data;
      return data.map((json) => PracticeSession.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get specific practice session
  Future<PracticeSession> getSession(String id) async {
    try {
      final response = await _dio.get('/api/practice/sessions/$id');
      return PracticeSession.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get practice statistics
  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _dio.get('/api/practice/stats');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Get sessions by date range
  Future<List<PracticeSession>> getSessionsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dio.get(
        '/api/practice/sessions/range',
        queryParameters: {
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );

      final List<dynamic> data = response.data;
      return data.map((json) => PracticeSession.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete all sessions
  Future<void> deleteAllSessions() async {
    try {
      await _dio.delete('/api/practice/sessions');
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete specific session
  Future<void> deleteSession(String id) async {
    try {
      await _dio.delete('/api/practice/sessions/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiTimeoutException('Request timeout. Please check your connection.');
        
        case DioExceptionType.connectionError:
          return ApiConnectionException('Connection failed. Please check your internet connection.');
        
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = error.response?.data?['error'] ?? 'Server error';
          
          if (statusCode == 400) {
            return ApiBadRequestException(message);
          } else if (statusCode == 404) {
            return ApiNotFoundException('Resource not found');
          } else if (statusCode == 500) {
            return ApiServerException('Server error. Please try again later.');
          } else {
            return ApiException('API error ($statusCode): $message');
          }
        
        case DioExceptionType.cancel:
          return ApiCancelledException('Request was cancelled');
        
        default:
          return ApiConnectionException('Network error: ${error.message}');
      }
    }
    
    return ApiException('Unexpected error: ${error.toString()}');
  }

  void dispose() {
    _dio.close();
  }
}

// Custom exceptions for API errors
abstract class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  
  @override
  String toString() => message;
}

class ApiTimeoutException extends ApiException {
  const ApiTimeoutException(super.message);
}

class ApiConnectionException extends ApiException {
  const ApiConnectionException(super.message);
}

class ApiBadRequestException extends ApiException {
  const ApiBadRequestException(super.message);
}

class ApiNotFoundException extends ApiException {
  const ApiNotFoundException(super.message);
}

class ApiServerException extends ApiException {
  const ApiServerException(super.message);
}

class ApiCancelledException extends ApiException {
  const ApiCancelledException(super.message);
}