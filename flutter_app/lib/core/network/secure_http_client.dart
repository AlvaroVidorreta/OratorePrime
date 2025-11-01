import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../utils/logger.dart';
import '../security/security_manager.dart';
import 'http_client.dart';

/// Secure HTTP client with certificate validation and security features
class SecureHttpClient extends HttpClient {
  final SecurityManager _securityManager = SecurityManager();
  bool _certificateValidationEnabled = true;
  List<String> _pinnedCertificates = [];
  List<String> _trustedHosts = [];

  SecureHttpClient({
    String? apiKey,
    bool enableCertificateValidation = true,
    List<String>? pinnedCertificates,
    List<String>? trustedHosts,
  }) : super(apiKey: apiKey) {
    _certificateValidationEnabled = enableCertificateValidation;
    _pinnedCertificates = pinnedCertificates ?? [];
    _trustedHosts = trustedHosts ?? ['generativelanguage.googleapis.com'];
    
    _setupSecureInterceptors();
  }

  /// Setup security-focused interceptors
  void _setupSecureInterceptors() {
    // Certificate pinning and validation
    (_dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate = (client) {
      client.badCertificateCallback = _certificateValidationCallback;
      return client;
    };

    // Security headers interceptor
    _dio.interceptors.add(SecurityHeadersInterceptor());

    // Request sanitization interceptor
    _dio.interceptors.add(RequestSanitizationInterceptor(_securityManager));

    // Response validation interceptor
    _dio.interceptors.add(ResponseValidationInterceptor());
  }

  /// Certificate validation callback
  bool _certificateValidationCallback(X509Certificate cert, String host, int port) {
    try {
      Logger.debug('Validating certificate for host: $host');

      // Skip validation if disabled (not recommended for production)
      if (!_certificateValidationEnabled) {
        Logger.warning('Certificate validation is disabled');
        return true;
      }

      // Check if host is in trusted hosts list
      if (!_trustedHosts.contains(host)) {
        Logger.error('Host not in trusted hosts list: $host');
        return false;
      }

      // Perform certificate pinning if certificates are provided
      if (_pinnedCertificates.isNotEmpty) {
        final certPem = cert.pem;
        final isValidCert = _pinnedCertificates.any((pinnedCert) => 
            certPem.contains(pinnedCert));
        
        if (!isValidCert) {
          Logger.error('Certificate pinning validation failed for host: $host');
          return false;
        }
      }

      // Additional certificate validation
      if (!_validateCertificateDetails(cert, host)) {
        return false;
      }

      Logger.debug('Certificate validation passed for host: $host');
      return true;
    } catch (e) {
      Logger.error('Certificate validation error for host: $host', error: e);
      return false;
    }
  }

  /// Validate certificate details
  bool _validateCertificateDetails(X509Certificate cert, String host) {
    try {
      // Check certificate expiration
      final now = DateTime.now();
      if (cert.endValidity.isBefore(now)) {
        Logger.error('Certificate expired for host: $host');
        return false;
      }

      // Check if certificate is not yet valid
      if (cert.startValidity.isAfter(now)) {
        Logger.error('Certificate not yet valid for host: $host');
        return false;
      }

      // Check subject alternative names or common name
      final subject = cert.subject;
      if (!subject.contains(host) && !_checkSubjectAlternativeNames(cert, host)) {
        Logger.error('Certificate subject does not match host: $host');
        return false;
      }

      return true;
    } catch (e) {
      Logger.error('Certificate details validation failed', error: e);
      return false;
    }
  }

  /// Check subject alternative names (simplified implementation)
  bool _checkSubjectAlternativeNames(X509Certificate cert, String host) {
    try {
      // This is a simplified implementation
      // In a real app, you would parse the SAN extension properly
      final subject = cert.subject;
      return subject.contains(host) || subject.contains('*.googleapis.com');
    } catch (e) {
      Logger.error('SAN validation failed', error: e);
      return false;
    }
  }

  /// Make secure GET request with additional validation
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool useCache = true,
    Duration? cacheTtl,
  }) async {
    try {
      // Add security headers
      final secureOptions = _addSecurityHeaders(options);
      
      return await super.get<T>(
        path,
        queryParameters: queryParameters,
        options: secureOptions,
        cancelToken: cancelToken,
        useCache: useCache,
        cacheTtl: cacheTtl,
      );
    } catch (e) {
      Logger.error('Secure GET request failed', error: e);
      rethrow;
    }
  }

  /// Make secure POST request with additional validation
  @override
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
      // Add security headers
      final secureOptions = _addSecurityHeaders(options);
      
      // Sanitize request data
      final sanitizedData = _sanitizeRequestData(data);
      
      return await super.post<T>(
        path,
        data: sanitizedData,
        queryParameters: queryParameters,
        options: secureOptions,
        cancelToken: cancelToken,
        useCache: useCache,
        cacheTtl: cacheTtl,
      );
    } catch (e) {
      Logger.error('Secure POST request failed', error: e);
      rethrow;
    }
  }

  /// Add security headers to request options
  Options _addSecurityHeaders(Options? options) {
    final headers = Map<String, dynamic>.from(options?.headers ?? {});
    
    // Add security headers
    headers['X-Requested-With'] = 'XMLHttpRequest';
    headers['Cache-Control'] = 'no-cache, no-store, must-revalidate';
    headers['Pragma'] = 'no-cache';
    headers['Expires'] = '0';
    
    return Options(
      headers: headers,
      method: options?.method,
      sendTimeout: options?.sendTimeout,
      receiveTimeout: options?.receiveTimeout,
      extra: options?.extra,
      followRedirects: options?.followRedirects ?? false, // Disable redirects for security
      maxRedirects: 0,
      validateStatus: options?.validateStatus,
      receiveDataWhenStatusError: options?.receiveDataWhenStatusError,
      responseType: options?.responseType,
    );
  }

  /// Sanitize request data
  dynamic _sanitizeRequestData(dynamic data) {
    if (data == null) return data;
    
    try {
      if (data is Map<String, dynamic>) {
        final sanitized = <String, dynamic>{};
        
        for (final entry in data.entries) {
          if (entry.value is String) {
            sanitized[entry.key] = _securityManager.sanitizeInput(entry.value);
          } else {
            sanitized[entry.key] = entry.value;
          }
        }
        
        return sanitized;
      } else if (data is String) {
        return _securityManager.sanitizeInput(data);
      }
      
      return data;
    } catch (e) {
      Logger.error('Request data sanitization failed', error: e);
      return data;
    }
  }

  /// Add trusted host
  void addTrustedHost(String host) {
    if (!_trustedHosts.contains(host)) {
      _trustedHosts.add(host);
      Logger.debug('Added trusted host: $host');
    }
  }

  /// Remove trusted host
  void removeTrustedHost(String host) {
    _trustedHosts.remove(host);
    Logger.debug('Removed trusted host: $host');
  }

  /// Add pinned certificate
  void addPinnedCertificate(String certificate) {
    if (!_pinnedCertificates.contains(certificate)) {
      _pinnedCertificates.add(certificate);
      Logger.debug('Added pinned certificate');
    }
  }

  /// Enable/disable certificate validation
  void setCertificateValidation(bool enabled) {
    _certificateValidationEnabled = enabled;
    Logger.info('Certificate validation ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Get security status
  SecurityClientStatus getSecurityStatus() {
    return SecurityClientStatus(
      certificateValidationEnabled: _certificateValidationEnabled,
      pinnedCertificatesCount: _pinnedCertificates.length,
      trustedHostsCount: _trustedHosts.length,
    );
  }
}

/// Security headers interceptor
class SecurityHeadersInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Ensure secure headers are present
    options.headers['User-Agent'] = 'Oratore/1.0.0 (Flutter; Secure)';
    options.headers['Accept'] = 'application/json';
    options.headers['Accept-Encoding'] = 'gzip, deflate';
    
    // Remove potentially sensitive headers
    options.headers.remove('Referer');
    options.headers.remove('Origin');
    
    handler.next(options);
  }
}

/// Request sanitization interceptor
class RequestSanitizationInterceptor extends Interceptor {
  final SecurityManager _securityManager;
  
  RequestSanitizationInterceptor(this._securityManager);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      // Validate API key format if present
      final authHeader = options.headers['Authorization'] as String?;
      if (authHeader != null) {
        final apiKey = authHeader.replaceFirst('Bearer ', '');
        if (!_securityManager.isValidApiKey(apiKey)) {
          Logger.warning('Invalid API key format detected');
        }
      }

      // Sanitize query parameters
      if (options.queryParameters.isNotEmpty) {
        final sanitizedParams = <String, dynamic>{};
        for (final entry in options.queryParameters.entries) {
          if (entry.value is String) {
            sanitizedParams[entry.key] = _securityManager.sanitizeInput(entry.value);
          } else {
            sanitizedParams[entry.key] = entry.value;
          }
        }
        options.queryParameters = sanitizedParams;
      }

      handler.next(options);
    } catch (e) {
      Logger.error('Request sanitization failed', error: e);
      handler.next(options);
    }
  }
}

/// Response validation interceptor
class ResponseValidationInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    try {
      // Validate response headers
      final contentType = response.headers.value('content-type');
      if (contentType != null && !contentType.contains('application/json')) {
        Logger.warning('Unexpected content type: $contentType');
      }

      // Check for security headers in response
      final securityHeaders = [
        'strict-transport-security',
        'x-content-type-options',
        'x-frame-options',
        'x-xss-protection',
      ];

      for (final header in securityHeaders) {
        if (!response.headers.map.containsKey(header)) {
          Logger.debug('Missing security header: $header');
        }
      }

      // Validate response size
      final contentLength = response.headers.value('content-length');
      if (contentLength != null) {
        final length = int.tryParse(contentLength);
        if (length != null && length > 10 * 1024 * 1024) { // 10MB limit
          Logger.warning('Large response detected: ${length} bytes');
        }
      }

      handler.next(response);
    } catch (e) {
      Logger.error('Response validation failed', error: e);
      handler.next(response);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log security-related errors
    if (err.type == DioExceptionType.connectionError) {
      Logger.error('Connection security error: ${err.message}');
    } else if (err.response?.statusCode == 401) {
      Logger.error('Authentication error - possible API key issue');
    } else if (err.response?.statusCode == 403) {
      Logger.error('Authorization error - access denied');
    }

    handler.next(err);
  }
}

/// Security client status
class SecurityClientStatus {
  final bool certificateValidationEnabled;
  final int pinnedCertificatesCount;
  final int trustedHostsCount;

  const SecurityClientStatus({
    required this.certificateValidationEnabled,
    required this.pinnedCertificatesCount,
    required this.trustedHostsCount,
  });

  @override
  String toString() {
    return 'SecurityClientStatus(certValidation: $certificateValidationEnabled, pinnedCerts: $pinnedCertificatesCount, trustedHosts: $trustedHostsCount)';
  }
}