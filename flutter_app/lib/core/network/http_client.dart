import 'package:dio/dio.dart';
import '../utils/logger.dart';
import '../cache/cache_manager.dart';

/// HTTP client service with dio configuration for API requests
class HttpClient {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const Duration _connectTimeout = Duration(seconds: 30);
  static const Duration _receiveTimeout = Duration(seconds: 60);
  static const Duration _sendTimeout = Duration(seconds: 60);
  static const int _maxRetries = 3;

  late final Dio _dio;
  final CacheManager _cacheManager = CacheManager();

  HttpClient({String? apiKey}) {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      sendTimeout: _sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        if (apiKey != null) 'Authorization': 'Bearer $apiKey',
      },
    ));

    _setupInterceptors();
  }

  /// Configure request/response interceptors for logging and error handling
  void _setupInterceptors() {
    // Request interceptor for logging
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        Logger.info('HTTP Request: ${options.method} ${options.path}');
        Logger.debug('Request headers: ${options.headers}');
        Logger.debug('Request data: ${options.data}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        Logger.info('HTTP Response: ${response.statusCode} ${response.requestOptions.path}');
        Logger.debug('Response data: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
        Logger.error('HTTP Error: ${error.message}');
        Logger.error('Error response: ${error.response?.data}');
        handler.next(error);
      },
    ));

    // Retry interceptor
    _dio.interceptors.add(RetryInterceptor(
      dio: _dio,
      logPrint: (message) => Logger.debug('Retry: $message'),
      retries: _maxRetries,
      retryDelays: const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
      ],
    ));
  }

  /// Make a GET request with caching
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool useCache = true,
    Duration? cacheTtl,
  }) async {
    try {
      // Generate cache key
      final cacheKey = _generateCacheKey('GET', path, queryParameters);
      
      // Try to get from cache first
      if (useCache) {
        final cachedData = await _cacheManager.getCachedApiResponse(cacheKey);
        if (cachedData != null) {
          Logger.debug('Returning cached response for: $path');
          return Response<T>(
            data: cachedData as T,
            statusCode: 200,
            requestOptions: RequestOptions(path: path),
          );
        }
      }

      // Make actual request
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      // Cache successful responses
      if (useCache && response.statusCode == 200 && response.data != null) {
        await _cacheManager.cacheApiResponse(
          cacheKey,
          response.data as Map<String, dynamic>,
          ttl: cacheTtl,
        );
      }

      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool useCache = false,
    Duration? cacheTtl,
  }) async {
    try {
      // Generate cache key for POST requests (if caching enabled)
      String? cacheKey;
      if (useCache) {
        cacheKey = _generateCacheKey('POST', path, queryParameters, data);
        
        // Try to get from cache first
        final cachedData = await _cacheManager.getCachedApiResponse(cacheKey);
        if (cachedData != null) {
          Logger.debug('Returning cached POST response for: $path');
          return Response<T>(
            data: cachedData as T,
            statusCode: 200,
            requestOptions: RequestOptions(path: path),
          );
        }
      }

      // Make actual request
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );

      // Cache successful responses if requested
      if (useCache && cacheKey != null && response.statusCode == 200 && response.data != null) {
        await _cacheManager.cacheApiResponse(
          cacheKey,
          response.data as Map<String, dynamic>,
          ttl: cacheTtl,
        );
      }

      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle and transform errors into appropriate exceptions
  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ConnectionException('Request timeout. Please check your connection.');
        
        case DioExceptionType.connectionError:
          return ConnectionException('Connection failed. Please check your internet connection.');
        
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = error.response?.data?['error']?['message'] ?? 'Server error';
          
          if (statusCode == 401) {
            return AuthenticationException('Invalid API key or authentication failed.');
          } else if (statusCode == 429) {
            return RateLimitException('Too many requests. Please try again later.');
          } else if (statusCode != null && statusCode >= 500) {
            return ServerException('Server error ($statusCode). Please try again later.');
          } else {
            return ApiException('API error ($statusCode): $message');
          }
        
        case DioExceptionType.cancel:
          return RequestCancelledException('Request was cancelled.');
        
        case DioExceptionType.unknown:
        default:
          return ConnectionException('Network error: ${error.message}');
      }
    }
    
    return ConnectionException('Unexpected error: ${error.toString()}');
  }

  /// Generate cache key for requests
  String _generateCacheKey(
    String method,
    String path,
    Map<String, dynamic>? queryParameters, [
    dynamic data,
  ]) {
    final buffer = StringBuffer();
    buffer.write('${method}_$path');
    
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final sortedParams = queryParameters.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      buffer.write('_${sortedParams.map((e) => '${e.key}=${e.value}').join('&')}');
    }
    
    if (data != null) {
      buffer.write('_${data.hashCode}');
    }
    
    return buffer.toString().replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
  }

  /// Close the HTTP client and clean up resources
  void close() {
    _dio.close();
  }
}

/// Custom retry interceptor for handling failed requests
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retries;
  final List<Duration> retryDelays;
  final void Function(String)? logPrint;

  RetryInterceptor({
    required this.dio,
    this.retries = 3,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
    this.logPrint,
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retryCount = extra['retryCount'] ?? 0;

    if (retryCount < retries && _shouldRetry(err)) {
      final delay = retryDelays.length > retryCount 
          ? retryDelays[retryCount] 
          : retryDelays.last;
      
      logPrint?.call('Retrying request (${retryCount + 1}/$retries) after ${delay.inSeconds}s');
      
      await Future.delayed(delay);
      
      final requestOptions = err.requestOptions;
      requestOptions.extra['retryCount'] = retryCount + 1;
      
      try {
        final response = await dio.fetch(requestOptions);
        handler.resolve(response);
      } catch (e) {
        if (e is DioException) {
          handler.next(e);
        } else {
          handler.next(err);
        }
      }
    } else {
      handler.next(err);
    }
  }

  bool _shouldRetry(DioException error) {
    // Retry on network errors and server errors (5xx)
    return error.type == DioExceptionType.connectionTimeout ||
           error.type == DioExceptionType.sendTimeout ||
           error.type == DioExceptionType.receiveTimeout ||
           error.type == DioExceptionType.connectionError ||
           (error.response?.statusCode != null && 
            error.response!.statusCode! >= 500);
  }
}

/// Base exception for network-related errors
abstract class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);
  
  @override
  String toString() => message;
}

/// Exception for general network connectivity issues
class ConnectionException extends NetworkException {
  const ConnectionException(super.message);
}

/// Exception for API authentication issues
class AuthenticationException extends NetworkException {
  const AuthenticationException(super.message);
}

/// Exception for rate limiting
class RateLimitException extends NetworkException {
  const RateLimitException(super.message);
}

/// Exception for server errors (5xx)
class ServerException extends NetworkException {
  const ServerException(super.message);
}

/// Exception for API errors (4xx)
class ApiException extends NetworkException {
  const ApiException(super.message);
}

/// Exception for cancelled requests
class RequestCancelledException extends NetworkException {
  const RequestCancelledException(super.message);
}