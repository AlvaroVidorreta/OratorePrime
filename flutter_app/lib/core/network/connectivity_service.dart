import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';

part 'connectivity_service.g.dart';

/// Service for monitoring network connectivity
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final StreamController<ConnectivityStatus> _statusController = 
      StreamController<ConnectivityStatus>.broadcast();
  
  ConnectivityStatus _currentStatus = ConnectivityStatus.unknown;
  Timer? _connectivityTimer;
  bool _isInitialized = false;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    if (_isInitialized) return;

    Logger.info('Initializing connectivity service');
    
    // Check initial connectivity
    await _checkConnectivity();
    
    // Start periodic connectivity checks
    _startPeriodicChecks();
    
    _isInitialized = true;
    Logger.info('Connectivity service initialized');
  }

  /// Get current connectivity status
  ConnectivityStatus get currentStatus => _currentStatus;

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get statusStream => _statusController.stream;

  /// Check if currently connected
  bool get isConnected => _currentStatus == ConnectivityStatus.connected;

  /// Check if currently disconnected
  bool get isDisconnected => _currentStatus == ConnectivityStatus.disconnected;

  /// Manually check connectivity
  Future<ConnectivityStatus> checkConnectivity() async {
    await _checkConnectivity();
    return _currentStatus;
  }

  /// Start periodic connectivity checks
  void _startPeriodicChecks() {
    _connectivityTimer?.cancel();
    _connectivityTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkConnectivity(),
    );
  }

  /// Check connectivity status
  Future<void> _checkConnectivity() async {
    try {
      // In a real app, this would use connectivity_plus package
      // For now, we'll simulate connectivity checking
      final isConnected = await _performConnectivityCheck();
      
      final newStatus = isConnected 
          ? ConnectivityStatus.connected 
          : ConnectivityStatus.disconnected;
      
      if (newStatus != _currentStatus) {
        _currentStatus = newStatus;
        _statusController.add(_currentStatus);
        
        Logger.info('Connectivity status changed: $_currentStatus');
      }
    } catch (e) {
      Logger.error('Failed to check connectivity', error: e);
      
      if (_currentStatus != ConnectivityStatus.unknown) {
        _currentStatus = ConnectivityStatus.unknown;
        _statusController.add(_currentStatus);
      }
    }
  }

  /// Perform actual connectivity check
  Future<bool> _performConnectivityCheck() async {
    try {
      // Simulate network check - in real app would ping a reliable server
      await Future.delayed(const Duration(milliseconds: 100));
      
      // For demo purposes, assume we're always connected
      // In real implementation, use connectivity_plus and http ping
      return true;
    } catch (e) {
      Logger.warning('Connectivity check failed', error: e);
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    Logger.info('Disposing connectivity service');
    _connectivityTimer?.cancel();
    _statusController.close();
    _isInitialized = false;
  }
}

/// Connectivity status enum
enum ConnectivityStatus {
  connected,
  disconnected,
  unknown,
}

extension ConnectivityStatusExtension on ConnectivityStatus {
  String get label {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'Conectado';
      case ConnectivityStatus.disconnected:
        return 'Sin conexión';
      case ConnectivityStatus.unknown:
        return 'Estado desconocido';
    }
  }

  bool get isConnected => this == ConnectivityStatus.connected;
  bool get isDisconnected => this == ConnectivityStatus.disconnected;
}

/// Provider for connectivity service
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  
  // Initialize service when first accessed
  service.initialize();
  
  // Clean up when provider is disposed
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

/// Provider for current connectivity status
@riverpod
class ConnectivityNotifier extends _$ConnectivityNotifier {
  StreamSubscription<ConnectivityStatus>? _subscription;

  @override
  ConnectivityStatus build() {
    final service = ref.watch(connectivityServiceProvider);
    
    // Listen to connectivity changes
    _subscription?.cancel();
    _subscription = service.statusStream.listen((status) {
      state = status;
    });
    
    // Clean up subscription when provider is disposed
    ref.onDispose(() {
      _subscription?.cancel();
    });
    
    return service.currentStatus;
  }

  /// Manually refresh connectivity status
  Future<void> refresh() async {
    final service = ref.read(connectivityServiceProvider);
    final status = await service.checkConnectivity();
    state = status;
  }
}

/// Provider for checking if device is online
@riverpod
bool isOnline(IsOnlineRef ref) {
  final status = ref.watch(connectivityNotifierProvider);
  return status.isConnected;
}

/// Provider for checking if device is offline
@riverpod
bool isOffline(IsOfflineRef ref) {
  final status = ref.watch(connectivityNotifierProvider);
  return status.isDisconnected;
}