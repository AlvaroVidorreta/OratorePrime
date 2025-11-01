import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../preferences/preferences_service.dart';
import '../services/app_service_locator.dart';
import '../utils/logger.dart';
import '../../shared/models/enums.dart';

part 'state_persistence_manager.g.dart';

/// Manager for persisting and restoring app state
class StatePersistenceManager {
  static const String _stateKey = 'app_state';
  static const String _sessionStateKey = 'session_state';
  static const String _uiStateKey = 'ui_state';

  final PreferencesService _preferencesService;

  StatePersistenceManager(this._preferencesService);

  /// Save app state
  Future<void> saveAppState(AppState state) async {
    try {
      Logger.info('Saving app state');
      
      final stateJson = jsonEncode(state.toJson());
      await _preferencesService.setString(_stateKey, stateJson);
      
      Logger.info('App state saved successfully');
    } catch (e) {
      Logger.error('Failed to save app state', error: e);
    }
  }

  /// Load app state
  Future<AppState?> loadAppState() async {
    try {
      Logger.info('Loading app state');
      
      final stateJson = await _preferencesService.getString(_stateKey);
      if (stateJson == null) {
        Logger.info('No saved app state found');
        return null;
      }
      
      final stateMap = jsonDecode(stateJson) as Map<String, dynamic>;
      final state = AppState.fromJson(stateMap);
      
      Logger.info('App state loaded successfully');
      return state;
    } catch (e) {
      Logger.error('Failed to load app state', error: e);
      return null;
    }
  }

  /// Save session state (for recording sessions)
  Future<void> saveSessionState(SessionState state) async {
    try {
      Logger.info('Saving session state');
      
      final stateJson = jsonEncode(state.toJson());
      await _preferencesService.setString(_sessionStateKey, stateJson);
      
      Logger.info('Session state saved successfully');
    } catch (e) {
      Logger.error('Failed to save session state', error: e);
    }
  }

  /// Load session state
  Future<SessionState?> loadSessionState() async {
    try {
      Logger.info('Loading session state');
      
      final stateJson = await _preferencesService.getString(_sessionStateKey);
      if (stateJson == null) {
        Logger.info('No saved session state found');
        return null;
      }
      
      final stateMap = jsonDecode(stateJson) as Map<String, dynamic>;
      final state = SessionState.fromJson(stateMap);
      
      Logger.info('Session state loaded successfully');
      return state;
    } catch (e) {
      Logger.error('Failed to load session state', error: e);
      return null;
    }
  }

  /// Save UI state (selected modes, filters, etc.)
  Future<void> saveUiState(UiState state) async {
    try {
      Logger.info('Saving UI state');
      
      final stateJson = jsonEncode(state.toJson());
      await _preferencesService.setString(_uiStateKey, stateJson);
      
      Logger.info('UI state saved successfully');
    } catch (e) {
      Logger.error('Failed to save UI state', error: e);
    }
  }

  /// Load UI state
  Future<UiState?> loadUiState() async {
    try {
      Logger.info('Loading UI state');
      
      final stateJson = await _preferencesService.getString(_uiStateKey);
      if (stateJson == null) {
        Logger.info('No saved UI state found');
        return null;
      }
      
      final stateMap = jsonDecode(stateJson) as Map<String, dynamic>;
      final state = UiState.fromJson(stateMap);
      
      Logger.info('UI state loaded successfully');
      return state;
    } catch (e) {
      Logger.error('Failed to load UI state', error: e);
      return null;
    }
  }

  /// Clear all saved state
  Future<void> clearAllState() async {
    try {
      Logger.info('Clearing all saved state');
      
      await Future.wait([
        _preferencesService.remove(_stateKey),
        _preferencesService.remove(_sessionStateKey),
        _preferencesService.remove(_uiStateKey),
      ]);
      
      Logger.info('All saved state cleared successfully');
    } catch (e) {
      Logger.error('Failed to clear saved state', error: e);
    }
  }

  /// Clear session state only
  Future<void> clearSessionState() async {
    try {
      Logger.info('Clearing session state');
      
      await _preferencesService.remove(_sessionStateKey);
      
      Logger.info('Session state cleared successfully');
    } catch (e) {
      Logger.error('Failed to clear session state', error: e);
    }
  }
}

/// App state for persistence
class AppState {
  final String? lastRoute;
  final DateTime lastActiveTime;
  final bool wasRecordingActive;
  final String? activeSessionId;

  const AppState({
    this.lastRoute,
    required this.lastActiveTime,
    this.wasRecordingActive = false,
    this.activeSessionId,
  });

  Map<String, dynamic> toJson() {
    return {
      'lastRoute': lastRoute,
      'lastActiveTime': lastActiveTime.toIso8601String(),
      'wasRecordingActive': wasRecordingActive,
      'activeSessionId': activeSessionId,
    };
  }

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      lastRoute: json['lastRoute'] as String?,
      lastActiveTime: DateTime.parse(json['lastActiveTime'] as String),
      wasRecordingActive: json['wasRecordingActive'] as bool? ?? false,
      activeSessionId: json['activeSessionId'] as String?,
    );
  }

  AppState copyWith({
    String? lastRoute,
    DateTime? lastActiveTime,
    bool? wasRecordingActive,
    String? activeSessionId,
  }) {
    return AppState(
      lastRoute: lastRoute ?? this.lastRoute,
      lastActiveTime: lastActiveTime ?? this.lastActiveTime,
      wasRecordingActive: wasRecordingActive ?? this.wasRecordingActive,
      activeSessionId: activeSessionId ?? this.activeSessionId,
    );
  }

  @override
  String toString() {
    return 'AppState(lastRoute: $lastRoute, lastActiveTime: $lastActiveTime, wasRecordingActive: $wasRecordingActive, activeSessionId: $activeSessionId)';
  }
}

/// Session state for persistence
class SessionState {
  final String? sessionId;
  final String? mode;
  final int? duration;
  final String? difficulty;
  final String? topic;
  final DateTime? startTime;
  final bool isPaused;

  const SessionState({
    this.sessionId,
    this.mode,
    this.duration,
    this.difficulty,
    this.topic,
    this.startTime,
    this.isPaused = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'mode': mode,
      'duration': duration,
      'difficulty': difficulty,
      'topic': topic,
      'startTime': startTime?.toIso8601String(),
      'isPaused': isPaused,
    };
  }

  factory SessionState.fromJson(Map<String, dynamic> json) {
    return SessionState(
      sessionId: json['sessionId'] as String?,
      mode: json['mode'] as String?,
      duration: json['duration'] as int?,
      difficulty: json['difficulty'] as String?,
      topic: json['topic'] as String?,
      startTime: json['startTime'] != null 
          ? DateTime.parse(json['startTime'] as String)
          : null,
      isPaused: json['isPaused'] as bool? ?? false,
    );
  }

  bool get hasActiveSession => sessionId != null && startTime != null;

  @override
  String toString() {
    return 'SessionState(sessionId: $sessionId, mode: $mode, duration: $duration, difficulty: $difficulty, topic: $topic, startTime: $startTime, isPaused: $isPaused)';
  }
}

/// UI state for persistence
class UiState {
  final String? selectedPracticeMode;
  final String? selectedDuration;
  final String? selectedDifficulty;
  final String? lastTopic;
  final Map<String, dynamic>? historyFilters;
  final String? progressTimeRange;

  const UiState({
    this.selectedPracticeMode,
    this.selectedDuration,
    this.selectedDifficulty,
    this.lastTopic,
    this.historyFilters,
    this.progressTimeRange,
  });

  Map<String, dynamic> toJson() {
    return {
      'selectedPracticeMode': selectedPracticeMode,
      'selectedDuration': selectedDuration,
      'selectedDifficulty': selectedDifficulty,
      'lastTopic': lastTopic,
      'historyFilters': historyFilters,
      'progressTimeRange': progressTimeRange,
    };
  }

  factory UiState.fromJson(Map<String, dynamic> json) {
    return UiState(
      selectedPracticeMode: json['selectedPracticeMode'] as String?,
      selectedDuration: json['selectedDuration'] as String?,
      selectedDifficulty: json['selectedDifficulty'] as String?,
      lastTopic: json['lastTopic'] as String?,
      historyFilters: json['historyFilters'] as Map<String, dynamic>?,
      progressTimeRange: json['progressTimeRange'] as String?,
    );
  }

  UiState copyWith({
    String? selectedPracticeMode,
    String? selectedDuration,
    String? selectedDifficulty,
    String? lastTopic,
    Map<String, dynamic>? historyFilters,
    String? progressTimeRange,
  }) {
    return UiState(
      selectedPracticeMode: selectedPracticeMode ?? this.selectedPracticeMode,
      selectedDuration: selectedDuration ?? this.selectedDuration,
      selectedDifficulty: selectedDifficulty ?? this.selectedDifficulty,
      lastTopic: lastTopic ?? this.lastTopic,
      historyFilters: historyFilters ?? this.historyFilters,
      progressTimeRange: progressTimeRange ?? this.progressTimeRange,
    );
  }

  @override
  String toString() {
    return 'UiState(selectedPracticeMode: $selectedPracticeMode, selectedDuration: $selectedDuration, selectedDifficulty: $selectedDifficulty, lastTopic: $lastTopic, historyFilters: $historyFilters, progressTimeRange: $progressTimeRange)';
  }
}

/// Provider for state persistence manager
@riverpod
StatePersistenceManager statePersistenceManager(StatePersistenceManagerRef ref) {
  final preferencesService = ref.watch(preferencesServiceProvider);
  return StatePersistenceManager(preferencesService);
}

/// Provider for app state persistence
@riverpod
class AppStatePersistence extends _$AppStatePersistence {
  @override
  Future<AppState?> build() async {
    final manager = ref.watch(statePersistenceManagerProvider);
    return await manager.loadAppState();
  }

  /// Save current app state
  Future<void> saveState(AppState state) async {
    final manager = ref.read(statePersistenceManagerProvider);
    await manager.saveAppState(state);
    this.state = AsyncValue.data(state);
  }

  /// Update last route
  Future<void> updateLastRoute(String route) async {
    final currentState = await future;
    final newState = (currentState ?? AppState(lastActiveTime: DateTime.now()))
        .copyWith(
          lastRoute: route,
          lastActiveTime: DateTime.now(),
        );
    await saveState(newState);
  }

  /// Update recording state
  Future<void> updateRecordingState({
    required bool isActive,
    String? sessionId,
  }) async {
    final currentState = await future;
    final newState = (currentState ?? AppState(lastActiveTime: DateTime.now()))
        .copyWith(
          wasRecordingActive: isActive,
          activeSessionId: sessionId,
          lastActiveTime: DateTime.now(),
        );
    await saveState(newState);
  }
}

/// Provider for session state persistence
@riverpod
class SessionStatePersistence extends _$SessionStatePersistence {
  @override
  Future<SessionState?> build() async {
    final manager = ref.watch(statePersistenceManagerProvider);
    return await manager.loadSessionState();
  }

  /// Save session state
  Future<void> saveState(SessionState state) async {
    final manager = ref.read(statePersistenceManagerProvider);
    await manager.saveSessionState(state);
    this.state = AsyncValue.data(state);
  }

  /// Clear session state
  Future<void> clearState() async {
    final manager = ref.read(statePersistenceManagerProvider);
    await manager.clearSessionState();
    this.state = const AsyncValue.data(null);
  }
}

/// Provider for UI state persistence
@riverpod
class UiStatePersistence extends _$UiStatePersistence {
  @override
  Future<UiState?> build() async {
    final manager = ref.watch(statePersistenceManagerProvider);
    return await manager.loadUiState();
  }

  /// Save UI state
  Future<void> saveState(UiState state) async {
    final manager = ref.read(statePersistenceManagerProvider);
    await manager.saveUiState(state);
    this.state = AsyncValue.data(state);
  }

  /// Update selected practice mode
  Future<void> updateSelectedMode(PracticeMode? mode) async {
    final currentState = await future;
    final newState = (currentState ?? const UiState())
        .copyWith(selectedPracticeMode: mode?.value);
    await saveState(newState);
  }

  /// Update selected duration
  Future<void> updateSelectedDuration(SessionDuration? duration) async {
    final currentState = await future;
    final newState = (currentState ?? const UiState())
        .copyWith(selectedDuration: duration?.value);
    await saveState(newState);
  }

  /// Update selected difficulty
  Future<void> updateSelectedDifficulty(DifficultyLevel? difficulty) async {
    final currentState = await future;
    final newState = (currentState ?? const UiState())
        .copyWith(selectedDifficulty: difficulty?.value);
    await saveState(newState);
  }
}