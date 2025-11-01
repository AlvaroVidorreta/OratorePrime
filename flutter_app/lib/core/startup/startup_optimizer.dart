import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/logger.dart';
import '../cache/cache_manager.dart';
import '../memory/memory_manager.dart';
import '../services/app_service_locator.dart';

/// Startup optimizer for improving app launch performance
class StartupOptimizer {
  static final StartupOptimizer _instance = StartupOptimizer._internal();
  factory StartupOptimizer() => _instance;
  StartupOptimizer._internal();

  bool _isOptimized = false;
  final Stopwatch _startupTimer = Stopwatch();
  final List<StartupTask> _tasks = [];
  final Map<String, Duration> _taskDurations = {};

  /// Initialize startup optimization
  Future<void> initialize() async {
    if (_isOptimized) return;

    _startupTimer.start();
    Logger.info('Starting app startup optimization');

    try {
      // Define startup tasks in order of priority
      _defineTasks();

      // Execute critical tasks first (blocking)
      await _executeCriticalTasks();

      // Execute non-critical tasks in background
      _executeBackgroundTasks();

      _isOptimized = true;
      _startupTimer.stop();
      
      Logger.info('Startup optimization completed in ${_startupTimer.elapsedMilliseconds}ms');
      _logTaskDurations();
    } catch (e) {
      Logger.error('Startup optimization failed', error: e);
      rethrow;
    }
  }

  /// Define all startup tasks
  void _defineTasks() {
    _tasks.addAll([
      // Critical tasks (must complete before UI)
      StartupTask(
        name: 'initialize_flutter_binding',
        priority: TaskPriority.critical,
        task: _initializeFlutterBinding,
      ),
      StartupTask(
        name: 'setup_error_handling',
        priority: TaskPriority.critical,
        task: _setupErrorHandling,
      ),
      StartupTask(
        name: 'initialize_core_services',
        priority: TaskPriority.critical,
        task: _initializeCoreServices,
      ),

      // High priority tasks (should complete quickly)
      StartupTask(
        name: 'initialize_cache',
        priority: TaskPriority.high,
        task: _initializeCache,
      ),
      StartupTask(
        name: 'initialize_memory_manager',
        priority: TaskPriority.high,
        task: _initializeMemoryManager,
      ),
      StartupTask(
        name: 'load_user_preferences',
        priority: TaskPriority.high,
        task: _loadUserPreferences,
      ),

      // Medium priority tasks (can be delayed)
      StartupTask(
        name: 'preload_assets',
        priority: TaskPriority.medium,
        task: _preloadAssets,
      ),
      StartupTask(
        name: 'initialize_analytics',
        priority: TaskPriority.medium,
        task: _initializeAnalytics,
      ),
      StartupTask(
        name: 'check_permissions',
        priority: TaskPriority.medium,
        task: _checkPermissions,
      ),

      // Low priority tasks (background only)
      StartupTask(
        name: 'cleanup_old_data',
        priority: TaskPriority.low,
        task: _cleanupOldData,
      ),
      StartupTask(
        name: 'preload_heavy_components',
        priority: TaskPriority.low,
        task: _preloadHeavyComponents,
      ),
      StartupTask(
        name: 'warm_up_services',
        priority: TaskPriority.low,
        task: _warmUpServices,
      ),
    ]);
  }

  /// Execute critical tasks synchronously
  Future<void> _executeCriticalTasks() async {
    final criticalTasks = _tasks
        .where((task) => task.priority == TaskPriority.critical)
        .toList();

    for (final task in criticalTasks) {
      await _executeTask(task);
    }
  }

  /// Execute background tasks asynchronously
  void _executeBackgroundTasks() {
    final backgroundTasks = _tasks
        .where((task) => task.priority != TaskPriority.critical)
        .toList();

    // Group tasks by priority
    final highPriorityTasks = backgroundTasks
        .where((task) => task.priority == TaskPriority.high)
        .toList();
    
    final mediumPriorityTasks = backgroundTasks
        .where((task) => task.priority == TaskPriority.medium)
        .toList();
    
    final lowPriorityTasks = backgroundTasks
        .where((task) => task.priority == TaskPriority.low)
        .toList();

    // Execute high priority tasks first
    Future.wait(highPriorityTasks.map(_executeTask)).then((_) {
      // Then medium priority tasks
      return Future.wait(mediumPriorityTasks.map(_executeTask));
    }).then((_) {
      // Finally low priority tasks
      return Future.wait(lowPriorityTasks.map(_executeTask));
    }).catchError((error) {
      Logger.error('Background task execution failed', error: error);
    });
  }

  /// Execute a single task with timing
  Future<void> _executeTask(StartupTask task) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      Logger.debug('Executing startup task: ${task.name}');
      await task.task();
      stopwatch.stop();
      
      _taskDurations[task.name] = stopwatch.elapsed;
      Logger.debug('Completed startup task: ${task.name} in ${stopwatch.elapsedMilliseconds}ms');
    } catch (e) {
      stopwatch.stop();
      Logger.error('Startup task failed: ${task.name}', error: e);
      
      if (task.priority == TaskPriority.critical) {
        rethrow;
      }
    }
  }

  /// Initialize Flutter binding
  Future<void> _initializeFlutterBinding() async {
    WidgetsFlutterBinding.ensureInitialized();
  }

  /// Setup global error handling
  Future<void> _setupErrorHandling() async {
    FlutterError.onError = (FlutterErrorDetails details) {
      Logger.error('Flutter error', error: details.exception, stackTrace: details.stack);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      Logger.error('Platform error', error: error, stackTrace: stack);
      return true;
    };
  }

  /// Initialize core services
  Future<void> _initializeCoreServices() async {
    await AppServiceLocator().initialize();
  }

  /// Initialize cache manager
  Future<void> _initializeCache() async {
    await CacheManager().initialize();
  }

  /// Initialize memory manager
  Future<void> _initializeMemoryManager() async {
    MemoryManager().initialize();
  }

  /// Load user preferences
  Future<void> _loadUserPreferences() async {
    // Load critical user preferences that affect app behavior
    // This would typically involve SharedPreferences or secure storage
    await Future.delayed(const Duration(milliseconds: 50)); // Simulate loading
  }

  /// Preload critical assets
  Future<void> _preloadAssets() async {
    try {
      // Preload critical images, fonts, and other assets
      // This helps avoid loading delays during app usage
      
      final assetPaths = [
        'assets/images/logo.png',
        'assets/images/placeholder.png',
        // Add other critical assets
      ];

      final futures = assetPaths.map((path) async {
        try {
          await rootBundle.load(path);
          Logger.debug('Preloaded asset: $path');
        } catch (e) {
          Logger.warning('Failed to preload asset: $path', error: e);
        }
      });

      await Future.wait(futures);
    } catch (e) {
      Logger.error('Asset preloading failed', error: e);
    }
  }

  /// Initialize analytics and crash reporting
  Future<void> _initializeAnalytics() async {
    try {
      // Initialize analytics services (Firebase, Crashlytics, etc.)
      // This is non-critical and can be done in background
      await Future.delayed(const Duration(milliseconds: 100)); // Simulate initialization
      Logger.debug('Analytics initialized');
    } catch (e) {
      Logger.error('Analytics initialization failed', error: e);
    }
  }

  /// Check and request necessary permissions
  Future<void> _checkPermissions() async {
    try {
      // Check microphone and storage permissions
      // This helps avoid permission dialogs during critical user flows
      await Future.delayed(const Duration(milliseconds: 50)); // Simulate permission check
      Logger.debug('Permissions checked');
    } catch (e) {
      Logger.error('Permission check failed', error: e);
    }
  }

  /// Cleanup old data and cache
  Future<void> _cleanupOldData() async {
    try {
      // Clean up old session data, expired cache entries, etc.
      final cacheManager = CacheManager();
      // Perform cleanup in background
      await Future.delayed(const Duration(milliseconds: 200)); // Simulate cleanup
      Logger.debug('Old data cleanup completed');
    } catch (e) {
      Logger.error('Data cleanup failed', error: e);
    }
  }

  /// Preload heavy components
  Future<void> _preloadHeavyComponents() async {
    try {
      // Preload heavy UI components, initialize expensive services
      // This helps reduce loading times when user navigates to these features
      await Future.delayed(const Duration(milliseconds: 300)); // Simulate preloading
      Logger.debug('Heavy components preloaded');
    } catch (e) {
      Logger.error('Heavy component preloading failed', error: e);
    }
  }

  /// Warm up services
  Future<void> _warmUpServices() async {
    try {
      // Warm up network connections, database connections, etc.
      // This helps reduce latency for first API calls
      await Future.delayed(const Duration(milliseconds: 150)); // Simulate warmup
      Logger.debug('Services warmed up');
    } catch (e) {
      Logger.error('Service warmup failed', error: e);
    }
  }

  /// Log task durations for performance analysis
  void _logTaskDurations() {
    Logger.info('Startup task durations:');
    _taskDurations.entries
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value))
        ..forEach((entry) {
          Logger.info('  ${entry.key}: ${entry.value.inMilliseconds}ms');
        });
  }

  /// Get startup performance info
  StartupInfo getStartupInfo() {
    return StartupInfo(
      totalDuration: _startupTimer.elapsed,
      taskDurations: Map.from(_taskDurations),
      isOptimized: _isOptimized,
    );
  }

  /// Execute task in isolate for CPU-intensive operations
  Future<T> _executeInIsolate<T>(
    Future<T> Function() task,
    String taskName,
  ) async {
    try {
      Logger.debug('Executing task in isolate: $taskName');
      
      final receivePort = ReceivePort();
      final isolate = await Isolate.spawn(
        _isolateEntryPoint,
        [receivePort.sendPort, task],
      );

      final result = await receivePort.first as T;
      isolate.kill();
      
      Logger.debug('Isolate task completed: $taskName');
      return result;
    } catch (e) {
      Logger.error('Isolate task failed: $taskName', error: e);
      rethrow;
    }
  }

  /// Isolate entry point
  static void _isolateEntryPoint(List<dynamic> args) async {
    final sendPort = args[0] as SendPort;
    final task = args[1] as Future<dynamic> Function();
    
    try {
      final result = await task();
      sendPort.send(result);
    } catch (e) {
      sendPort.send(e);
    }
  }
}

/// Startup task definition
class StartupTask {
  final String name;
  final TaskPriority priority;
  final Future<void> Function() task;

  const StartupTask({
    required this.name,
    required this.priority,
    required this.task,
  });
}

/// Task priority levels
enum TaskPriority {
  critical,  // Must complete before UI shows
  high,      // Should complete quickly
  medium,    // Can be delayed slightly
  low,       // Background only
}

/// Startup performance information
class StartupInfo {
  final Duration totalDuration;
  final Map<String, Duration> taskDurations;
  final bool isOptimized;

  const StartupInfo({
    required this.totalDuration,
    required this.taskDurations,
    required this.isOptimized,
  });

  @override
  String toString() {
    return 'StartupInfo(total: ${totalDuration.inMilliseconds}ms, tasks: ${taskDurations.length}, optimized: $isOptimized)';
  }
}