import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';
import '../services/app_service_locator.dart';
import '../../features/practice/presentation/providers/recording_session_provider.dart';

part 'app_lifecycle_manager.g.dart';

/// Manager for handling app lifecycle events
class AppLifecycleManager with WidgetsBindingObserver {
  static final AppLifecycleManager _instance = AppLifecycleManager._internal();
  factory AppLifecycleManager() => _instance;
  AppLifecycleManager._internal();

  final StreamController<AppLifecycleState> _stateController = 
      StreamController<AppLifecycleState>.broadcast();
  
  AppLifecycleState _currentState = AppLifecycleState.resumed;
  bool _isInitialized = false;
  WidgetRef? _ref;

  /// Initialize lifecycle management
  void initialize(WidgetRef ref) {
    if (_isInitialized) return;

    _ref = ref;
    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
    
    Logger.info('App lifecycle manager initialized');
  }

  /// Get current app lifecycle state
  AppLifecycleState get currentState => _currentState;

  /// Stream of app lifecycle state changes
  Stream<AppLifecycleState> get stateStream => _stateController.stream;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    Logger.info('App lifecycle state changed: $state');
    
    final previousState = _currentState;
    _currentState = state;
    _stateController.add(state);
    
    _handleLifecycleChange(previousState, state);
  }

  /// Handle lifecycle state changes
  void _handleLifecycleChange(AppLifecycleState previous, AppLifecycleState current) {
    switch (current) {
      case AppLifecycleState.resumed:
        _handleAppResumed(previous);
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
        _handleAppInactive();
        break;
      case AppLifecycleState.detached:
        _handleAppDetached();
        break;
      case AppLifecycleState.hidden:
        _handleAppHidden();
        break;
    }
  }

  /// Handle app resumed
  void _handleAppResumed(AppLifecycleState previousState) {
    Logger.info('App resumed from state: $previousState');
    
    // Refresh connectivity status
    try {
      // This would refresh connectivity and other services
      Logger.info('Refreshing app services after resume');
    } catch (e) {
      Logger.error('Failed to refresh services on app resume', error: e);
    }
  }

  /// Handle app paused (backgrounded)
  void _handleAppPaused() {
    Logger.info('App paused (backgrounded)');
    
    // Handle recording session if active
    _handleRecordingOnBackground();
    
    // Save any pending data
    _savePendingData();
  }

  /// Handle app inactive
  void _handleAppInactive() {
    Logger.info('App inactive');
    
    // Prepare for potential backgrounding
    _prepareForBackground();
  }

  /// Handle app detached
  void _handleAppDetached() {
    Logger.info('App detached');
    
    // Clean up resources
    _cleanupResources();
  }

  /// Handle app hidden
  void _handleAppHidden() {
    Logger.info('App hidden');
    
    // Similar to paused but for newer Android versions
    _handleRecordingOnBackground();
  }

  /// Handle recording session when app goes to background
  void _handleRecordingOnBackground() {
    if (_ref == null) return;

    try {
      final recordingSessionState = _ref!.read(recordingSessionNotifierProvider);
      
      if (recordingSessionState.isActive) {
        Logger.info('Recording session is active during backgrounding');
        
        // In a real app, you might want to:
        // 1. Continue recording in background (requires background permissions)
        // 2. Pause recording and resume when app returns
        // 3. Show notification to user about ongoing recording
        
        // For now, we'll log the event and let recording continue
        Logger.info('Continuing recording session in background');
      }
    } catch (e) {
      Logger.error('Failed to handle recording on background', error: e);
    }
  }

  /// Save any pending data before backgrounding
  void _savePendingData() {
    try {
      Logger.info('Saving pending data before backgrounding');
      
      // Save any unsaved state, preferences, etc.
      // This is where you'd persist any temporary data
      
    } catch (e) {
      Logger.error('Failed to save pending data', error: e);
    }
  }

  /// Prepare for potential backgrounding
  void _prepareForBackground() {
    try {
      Logger.info('Preparing for potential backgrounding');
      
      // Reduce resource usage, pause non-essential operations
      
    } catch (e) {
      Logger.error('Failed to prepare for background', error: e);
    }
  }

  /// Clean up resources when app is detached
  void _cleanupResources() {
    try {
      Logger.info('Cleaning up resources on app detach');
      
      // Close database connections, cancel timers, etc.
      AppServiceLocator().dispose();
      
    } catch (e) {
      Logger.error('Failed to cleanup resources', error: e);
    }
  }

  /// Dispose lifecycle manager
  void dispose() {
    Logger.info('Disposing app lifecycle manager');
    
    if (_isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _stateController.close();
      _isInitialized = false;
    }
  }

  /// Check if app is in foreground
  bool get isInForeground => _currentState == AppLifecycleState.resumed;

  /// Check if app is in background
  bool get isInBackground => 
      _currentState == AppLifecycleState.paused || 
      _currentState == AppLifecycleState.hidden;

  /// Check if app is inactive
  bool get isInactive => _currentState == AppLifecycleState.inactive;
}

/// Provider for app lifecycle manager
final appLifecycleManagerProvider = Provider<AppLifecycleManager>((ref) {
  final manager = AppLifecycleManager();
  manager.initialize(ref);
  
  ref.onDispose(() {
    manager.dispose();
  });
  
  return manager;
});

/// Provider for current app lifecycle state
@riverpod
class AppLifecycleNotifier extends _$AppLifecycleNotifier {
  StreamSubscription<AppLifecycleState>? _subscription;

  @override
  AppLifecycleState build() {
    final manager = ref.watch(appLifecycleManagerProvider);
    
    // Listen to lifecycle changes
    _subscription?.cancel();
    _subscription = manager.stateStream.listen((state) {
      this.state = state;
    });
    
    // Clean up subscription when provider is disposed
    ref.onDispose(() {
      _subscription?.cancel();
    });
    
    return manager.currentState;
  }
}

/// Provider for checking if app is in foreground
@riverpod
bool isAppInForeground(IsAppInForegroundRef ref) {
  final state = ref.watch(appLifecycleNotifierProvider);
  return state == AppLifecycleState.resumed;
}

/// Provider for checking if app is in background
@riverpod
bool isAppInBackground(IsAppInBackgroundRef ref) {
  final state = ref.watch(appLifecycleNotifierProvider);
  return state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
}