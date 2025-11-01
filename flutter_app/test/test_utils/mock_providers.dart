import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';

import 'package:oratore/shared/models/practice_session.dart';
import 'package:oratore/shared/models/analysis_result.dart';
import 'package:oratore/shared/models/enums.dart';
import 'package:oratore/features/practice/data/services/practice_session_service.dart';
import 'package:oratore/features/practice/data/repositories/session_repository.dart';
import 'package:oratore/features/practice/data/audio_recording_repository.dart';
import 'package:oratore/features/practice/data/ai_analysis_repository.dart';
import 'package:oratore/core/network/connectivity_service.dart';
import 'package:oratore/core/preferences/preferences_service.dart';
import 'package:oratore/core/database/database_service.dart';

import 'test_helpers.dart';

/// Mock providers for testing
class MockProviders {
  /// Get standard test provider overrides
  static List<Override> getTestOverrides() {
    return [
      sessionRepositoryProvider.overrideWith((ref) => MockSessionRepository()),
      audioRecordingRepositoryProvider.overrideWith((ref) => MockAudioRecordingRepository()),
      aiAnalysisRepositoryProvider.overrideWith((ref) => MockAiAnalysisRepository()),
      connectivityServiceProvider.overrideWith((ref) => MockConnectivityService()),
      preferencesServiceProvider.overrideWith((ref) => MockPreferencesService()),
      databaseServiceProvider.overrideWith((ref) => MockDatabaseService()),
    ];
  }

  /// Get error provider overrides for testing error scenarios
  static List<Override> getErrorProviderOverrides() {
    return [
      sessionRepositoryProvider.overrideWith((ref) => MockSessionRepositoryWithErrors()),
      audioRecordingRepositoryProvider.overrideWith((ref) => MockAudioRecordingRepositoryWithErrors()),
      aiAnalysisRepositoryProvider.overrideWith((ref) => MockAiAnalysisRepositoryWithErrors()),
    ];
  }

  /// Get offline provider overrides for testing offline scenarios
  static List<Override> getOfflineProviderOverrides() {
    return [
      connectivityServiceProvider.overrideWith((ref) => MockOfflineConnectivityService()),
      aiAnalysisRepositoryProvider.overrideWith((ref) => MockOfflineAiAnalysisRepository()),
    ];
  }
}

/// Mock session repository
class MockSessionRepository extends Mock implements SessionRepository {
  final List<PracticeSession> _sessions = [];

  @override
  Future<void> saveSession(PracticeSession session) async {
    await TestHelpers.simulateNetworkDelay();
    _sessions.add(session);
  }

  @override
  Future<PracticeSession?> getSession(String id) async {
    await TestHelpers.simulateNetworkDelay();
    try {
      return _sessions.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<PracticeSession>> getAllSessions() async {
    await TestHelpers.simulateNetworkDelay();
    return List.from(_sessions);
  }

  @override
  Future<void> updateSession(PracticeSession session) async {
    await TestHelpers.simulateNetworkDelay();
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _sessions[index] = session;
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    await TestHelpers.simulateNetworkDelay();
    _sessions.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> deleteAllSessions() async {
    await TestHelpers.simulateNetworkDelay();
    _sessions.clear();
  }

  @override
  Future<List<PracticeSession>> getCompletedSessions() async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => s.isCompleted).toList();
  }

  @override
  Future<List<PracticeSession>> getSessionsForProgress({
    DateTime? since,
    int? limit,
  }) async {
    await TestHelpers.simulateNetworkDelay();
    var filtered = _sessions.where((s) => s.isCompleted);
    
    if (since != null) {
      filtered = filtered.where((s) => s.createdAt.isAfter(since));
    }
    
    var result = filtered.toList();
    if (limit != null && result.length > limit) {
      result = result.take(limit).toList();
    }
    
    return result;
  }

  // Implement other required methods with mock behavior
  @override
  Future<List<PracticeSession>> getSessionsByMode(PracticeMode mode) async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => s.mode == mode).toList();
  }

  @override
  Future<List<PracticeSession>> getSessionsByDifficulty(DifficultyLevel difficulty) async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => s.difficulty == difficulty).toList();
  }

  @override
  Future<List<PracticeSession>> getSessionsByDateRange(DateTime startDate, DateTime endDate) async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => 
      s.createdAt.isAfter(startDate) && s.createdAt.isBefore(endDate)
    ).toList();
  }

  @override
  Future<List<PracticeSession>> getSessionsSorted({bool ascending = false, int? limit, int? offset}) async {
    await TestHelpers.simulateNetworkDelay();
    var sorted = List<PracticeSession>.from(_sessions);
    sorted.sort((a, b) => ascending 
      ? a.createdAt.compareTo(b.createdAt)
      : b.createdAt.compareTo(a.createdAt));
    
    if (offset != null) {
      sorted = sorted.skip(offset).toList();
    }
    
    if (limit != null) {
      sorted = sorted.take(limit).toList();
    }
    
    return sorted;
  }

  @override
  Future<List<PracticeSession>> getIncompleteSession() async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => !s.isCompleted).toList();
  }

  @override
  Future<List<PracticeSession>> searchSessions(String query) async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.where((s) => 
      s.topic?.toLowerCase().contains(query.toLowerCase()) == true ||
      s.transcript?.toLowerCase().contains(query.toLowerCase()) == true
    ).toList();
  }

  @override
  Future<Map<PracticeMode, int>> getSessionCountByMode() async {
    await TestHelpers.simulateNetworkDelay();
    final counts = <PracticeMode, int>{};
    for (final session in _sessions) {
      counts[session.mode] = (counts[session.mode] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Future<Map<DifficultyLevel, double>> getAverageScoresByDifficulty() async {
    await TestHelpers.simulateNetworkDelay();
    final scores = <DifficultyLevel, List<int>>{};
    
    for (final session in _sessions.where((s) => s.feedback != null)) {
      final difficulty = session.difficulty;
      final score = session.feedback!.overallScore;
      scores[difficulty] = (scores[difficulty] ?? [])..add(score);
    }
    
    final averages = <DifficultyLevel, double>{};
    for (final entry in scores.entries) {
      averages[entry.key] = entry.value.reduce((a, b) => a + b) / entry.value.length;
    }
    
    return averages;
  }

  @override
  Future<void> batchInsertSessions(List<PracticeSession> sessions) async {
    await TestHelpers.simulateNetworkDelay();
    _sessions.addAll(sessions);
  }

  @override
  Future<void> batchDeleteSessions(List<String> sessionIds) async {
    await TestHelpers.simulateNetworkDelay();
    _sessions.removeWhere((s) => sessionIds.contains(s.id));
  }

  @override
  Future<int> getTotalSessionCount() async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.length;
  }

  @override
  Future<bool> sessionExists(String id) async {
    await TestHelpers.simulateNetworkDelay();
    return _sessions.any((s) => s.id == id);
  }
}

/// Mock audio recording repository
class MockAudioRecordingRepository extends Mock implements AudioRecordingRepository {
  bool _isRecording = false;
  
  @override
  Future<void> startRecording() async {
    await TestHelpers.simulateNetworkDelay();
    _isRecording = true;
  }

  @override
  Future<String> stopRecording() async {
    await TestHelpers.simulateNetworkDelay();
    _isRecording = false;
    return 'mock_audio_data_base64';
  }

  @override
  Future<void> pauseRecording() async {
    await TestHelpers.simulateNetworkDelay();
  }

  @override
  Future<void> resumeRecording() async {
    await TestHelpers.simulateNetworkDelay();
  }

  @override
  Future<void> cancelRecording() async {
    await TestHelpers.simulateNetworkDelay();
    _isRecording = false;
  }

  @override
  Future<bool> hasPermission() async {
    await TestHelpers.simulateNetworkDelay();
    return true;
  }

  @override
  Future<bool> requestPermission() async {
    await TestHelpers.simulateNetworkDelay();
    return true;
  }

  @override
  Stream<RecordingState> get recordingStream => Stream.periodic(
    const Duration(milliseconds: 100),
    (count) => RecordingState(
      status: _isRecording ? RecordingStatus.recording : RecordingStatus.idle,
      duration: Duration(milliseconds: count * 100),
      timestamp: DateTime.now(),
    ),
  );

  @override
  Future<void> dispose() async {}
}

/// Mock AI analysis repository
class MockAiAnalysisRepository extends Mock implements AiAnalysisRepository {
  @override
  Future<String> transcribeAudio(String audioBase64) async {
    await TestHelpers.simulateProcessingDelay();
    return 'Esta es una transcripción de prueba del audio grabado. El usuario habló sobre el tema seleccionado con claridad y fluidez.';
  }

  @override
  Future<AnalysisResult> analyzeRhetoric(
    String transcript,
    DifficultyLevel difficulty,
    PracticeMode mode,
    String? topic,
  ) async {
    await TestHelpers.simulateProcessingDelay();
    
    return AnalysisResult(
      overallScore: 85,
      structure: const ScoreDetail(
        score: 80,
        feedback: 'Buena estructura general',
        suggestions: ['Añadir más transiciones entre ideas'],
      ),
      clarity: const ScoreDetail(
        score: 90,
        feedback: 'Excelente claridad en la pronunciación',
        suggestions: ['Mantener este nivel de claridad'],
      ),
      fluency: const ScoreDetail(
        score: 85,
        feedback: 'Buena fluidez con pausas menores',
        suggestions: ['Reducir las muletillas'],
      ),
      fillerWords: const FillerWordsAnalysis(
        count: 3,
        types: ['eh', 'mm'],
        frequency: 0.1,
      ),
      pauses: const PauseAnalysis(
        count: 5,
        averageDuration: 1.2,
        longestPause: 2.5,
      ),
      suggestions: const [
        'Practicar con un cronómetro para mejorar el ritmo',
        'Trabajar en reducir las muletillas',
        'Añadir más variedad vocal',
      ],
    );
  }
}

/// Mock connectivity service
class MockConnectivityService extends Mock implements ConnectivityService {
  @override
  ConnectivityStatus get currentStatus => ConnectivityStatus.connected;

  @override
  Stream<ConnectivityStatus> get statusStream => Stream.value(ConnectivityStatus.connected);

  @override
  bool get isConnected => true;

  @override
  bool get isDisconnected => false;

  @override
  Future<ConnectivityStatus> checkConnectivity() async {
    await TestHelpers.simulateNetworkDelay();
    return ConnectivityStatus.connected;
  }

  @override
  Future<void> initialize() async {}

  @override
  void dispose() {}
}

/// Mock preferences service
class MockPreferencesService extends Mock implements PreferencesService {
  final Map<String, dynamic> _preferences = {};

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getString(String key) async {
    await TestHelpers.simulateNetworkDelay();
    return _preferences[key] as String?;
  }

  @override
  Future<void> setString(String key, String value) async {
    await TestHelpers.simulateNetworkDelay();
    _preferences[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async {
    await TestHelpers.simulateNetworkDelay();
    return _preferences[key] as bool?;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    await TestHelpers.simulateNetworkDelay();
    _preferences[key] = value;
  }

  @override
  Future<int?> getInt(String key) async {
    await TestHelpers.simulateNetworkDelay();
    return _preferences[key] as int?;
  }

  @override
  Future<void> setInt(String key, int value) async {
    await TestHelpers.simulateNetworkDelay();
    _preferences[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    await TestHelpers.simulateNetworkDelay();
    _preferences.remove(key);
  }

  @override
  Future<void> clear() async {
    await TestHelpers.simulateNetworkDelay();
    _preferences.clear();
  }

  @override
  Future<void> clearAllPreferences() async {
    await clear();
  }

  @override
  Future<UserPreferences> getUserPreferences() async {
    await TestHelpers.simulateNetworkDelay();
    return const UserPreferences(); // Return default preferences
  }

  @override
  Future<void> saveUserPreferences(UserPreferences preferences) async {
    await TestHelpers.simulateNetworkDelay();
    // Save preferences to mock storage
  }
}

/// Mock database service
class MockDatabaseService extends Mock implements DatabaseService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> close() async {}

  @override
  Future<Database> get database async => throw UnimplementedError('Mock database');
}

// Error versions for testing error scenarios

class MockSessionRepositoryWithErrors extends MockSessionRepository {
  @override
  Future<void> saveSession(PracticeSession session) async {
    await TestHelpers.simulateNetworkDelay();
    throw TestHelpers.createTestError('Failed to save session');
  }
}

class MockAudioRecordingRepositoryWithErrors extends MockAudioRecordingRepository {
  @override
  Future<void> startRecording() async {
    await TestHelpers.simulateNetworkDelay();
    throw TestHelpers.createTestError('Failed to start recording');
  }
}

class MockAiAnalysisRepositoryWithErrors extends MockAiAnalysisRepository {
  @override
  Future<String> transcribeAudio(String audioBase64) async {
    await TestHelpers.simulateProcessingDelay();
    throw TestHelpers.createTestTimeoutError('Transcription timeout');
  }
}

// Offline versions for testing offline scenarios

class MockOfflineConnectivityService extends MockConnectivityService {
  @override
  ConnectivityStatus get currentStatus => ConnectivityStatus.disconnected;

  @override
  Stream<ConnectivityStatus> get statusStream => Stream.value(ConnectivityStatus.disconnected);

  @override
  bool get isConnected => false;

  @override
  bool get isDisconnected => true;
}

class MockOfflineAiAnalysisRepository extends MockAiAnalysisRepository {
  @override
  Future<String> transcribeAudio(String audioBase64) async {
    await TestHelpers.simulateProcessingDelay();
    throw TestHelpers.createTestError('No internet connection');
  }

  @override
  Future<AnalysisResult> analyzeRhetoric(
    String transcript,
    DifficultyLevel difficulty,
    PracticeMode mode,
    String? topic,
  ) async {
    await TestHelpers.simulateProcessingDelay();
    throw TestHelpers.createTestError('No internet connection');
  }
}