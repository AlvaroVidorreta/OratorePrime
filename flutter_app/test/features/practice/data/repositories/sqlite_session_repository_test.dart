import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../../../../lib/core/database/database_service.dart';
import '../../../../../lib/core/database/database_exceptions.dart';
import '../../../../../lib/features/practice/data/repositories/sqlite_session_repository.dart';
import '../../../../../lib/shared/models/practice_session.dart';
import '../../../../../lib/shared/models/analysis_result.dart';
import '../../../../../lib/shared/models/enums.dart';

// Helper methods
PracticeSession _createTestSession({
  String? id,
  PracticeMode mode = PracticeMode.free,
  SessionDuration duration = SessionDuration.medium,
  DifficultyLevel difficulty = DifficultyLevel.moderate,
  String? topic = 'Test topic',
  String? transcript,
  AnalysisResult? feedback,
  DateTime? createdAt,
}) {
  return PracticeSession(
    id: id ?? const Uuid().v4(),
    mode: mode,
    duration: duration,
    difficulty: difficulty,
    topic: topic,
    transcript: transcript,
    feedback: feedback,
    createdAt: createdAt ?? DateTime.now(),
  );
}

AnalysisResult _createTestAnalysisResult({
  int overallScore = 75,
  int structureScore = 80,
  int clarityScore = 70,
  int fluencyScore = 75,
}) {
  return AnalysisResult(
    overallScore: overallScore,
    structure: ScoreDetail(score: structureScore, feedback: 'Good structure'),
    clarity: ScoreDetail(score: clarityScore, feedback: 'Clear speech'),
    fluency: ScoreDetail(score: fluencyScore, feedback: 'Good fluency'),
    fillerWords: const FillerWordsAnalysis(count: 3, examples: ['um', 'uh', 'like']),
    pauses: const PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.5),
    suggestions: const ['Practice more', 'Speak slower', 'Use fewer filler words'],
  );
}

void main() {
  group('SqliteSessionRepository Integration Tests', () {
    late DatabaseService databaseService;
    late SqliteSessionRepository repository;
    const uuid = Uuid();

    setUpAll(() {
      // Initialize FFI for testing
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      databaseService = DatabaseService.instance;
      repository = SqliteSessionRepository(databaseService);
      
      // Clean up any existing database
      try {
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore if database doesn't exist
      }
      
      // Initialize database
      await databaseService.database;
    });

    tearDown(() async {
      try {
        await databaseService.close();
        await databaseService.deleteDatabase();
      } catch (e) {
        // Ignore cleanup errors
      }
    });

    group('CRUD Operations', () {
      test('should save and retrieve a practice session', () async {
        // Arrange
        final session = _createTestSession();

        // Act
        await repository.saveSession(session);
        final retrievedSession = await repository.getSession(session.id);

        // Assert
        expect(retrievedSession, isNotNull);
        expect(retrievedSession!.id, equals(session.id));
        expect(retrievedSession.mode, equals(session.mode));
        expect(retrievedSession.duration, equals(session.duration));
        expect(retrievedSession.difficulty, equals(session.difficulty));
        expect(retrievedSession.topic, equals(session.topic));
        expect(retrievedSession.transcript, equals(session.transcript));
        expect(retrievedSession.createdAt.millisecondsSinceEpoch, 
               equals(session.createdAt.millisecondsSinceEpoch));
      });

      test('should save session with feedback', () async {
        // Arrange
        final feedback = _createTestAnalysisResult();
        final session = _createTestSession(feedback: feedback);

        // Act
        await repository.saveSession(session);
        final retrievedSession = await repository.getSession(session.id);

        // Assert
        expect(retrievedSession, isNotNull);
        expect(retrievedSession!.feedback, isNotNull);
        expect(retrievedSession.feedback!.overallScore, equals(feedback.overallScore));
        expect(retrievedSession.feedback!.structure.score, equals(feedback.structure.score));
        expect(retrievedSession.feedback!.clarity.score, equals(feedback.clarity.score));
        expect(retrievedSession.feedback!.fluency.score, equals(feedback.fluency.score));
      });

      test('should return null for non-existent session', () async {
        // Act
        final session = await repository.getSession('non-existent-id');

        // Assert
        expect(session, isNull);
      });

      test('should update existing session', () async {
        // Arrange
        final originalSession = _createTestSession();
        await repository.saveSession(originalSession);

        final updatedSession = originalSession.copyWith(
          transcript: 'Updated transcript',
          feedback: _createTestAnalysisResult(),
        );

        // Act
        await repository.updateSession(updatedSession);
        final retrievedSession = await repository.getSession(originalSession.id);

        // Assert
        expect(retrievedSession, isNotNull);
        expect(retrievedSession!.transcript, equals('Updated transcript'));
        expect(retrievedSession.feedback, isNotNull);
      });

      test('should throw RecordNotFoundException when updating non-existent session', () async {
        // Arrange
        final session = _createTestSession();

        // Act & Assert
        expect(
          () => repository.updateSession(session),
          throwsA(isA<RecordNotFoundException>()),
        );
      });

      test('should delete existing session', () async {
        // Arrange
        final session = _createTestSession();
        await repository.saveSession(session);

        // Verify session exists
        var retrievedSession = await repository.getSession(session.id);
        expect(retrievedSession, isNotNull);

        // Act
        await repository.deleteSession(session.id);

        // Assert
        retrievedSession = await repository.getSession(session.id);
        expect(retrievedSession, isNull);
      });

      test('should throw RecordNotFoundException when deleting non-existent session', () async {
        // Act & Assert
        expect(
          () => repository.deleteSession('non-existent-id'),
          throwsA(isA<RecordNotFoundException>()),
        );
      });

      test('should delete all sessions', () async {
        // Arrange
        final sessions = [
          _createTestSession(),
          _createTestSession(),
          _createTestSession(),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Verify sessions exist
        var allSessions = await repository.getAllSessions();
        expect(allSessions.length, equals(3));

        // Act
        await repository.deleteAllSessions();

        // Assert
        allSessions = await repository.getAllSessions();
        expect(allSessions, isEmpty);
      });
    });

    group('Query Operations', () {
      test('should retrieve all sessions sorted by creation date', () async {
        // Arrange
        final now = DateTime.now();
        final sessions = [
          _createTestSession(createdAt: now.subtract(const Duration(days: 2))),
          _createTestSession(createdAt: now.subtract(const Duration(days: 1))),
          _createTestSession(createdAt: now),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final retrievedSessions = await repository.getAllSessions();

        // Assert
        expect(retrievedSessions.length, equals(3));
        // Should be sorted by creation date descending (newest first)
        expect(retrievedSessions[0].createdAt.millisecondsSinceEpoch, 
               equals(now.millisecondsSinceEpoch));
        expect(retrievedSessions[1].createdAt.millisecondsSinceEpoch, 
               equals(now.subtract(const Duration(days: 1)).millisecondsSinceEpoch));
        expect(retrievedSessions[2].createdAt.millisecondsSinceEpoch, 
               equals(now.subtract(const Duration(days: 2)).millisecondsSinceEpoch));
      });

      test('should filter sessions by practice mode', () async {
        // Arrange
        final sessions = [
          _createTestSession(mode: PracticeMode.free),
          _createTestSession(mode: PracticeMode.random),
          _createTestSession(mode: PracticeMode.free),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final freeSessions = await repository.getSessionsByMode(PracticeMode.free);
        final randomSessions = await repository.getSessionsByMode(PracticeMode.random);

        // Assert
        expect(freeSessions.length, equals(2));
        expect(randomSessions.length, equals(1));
        expect(freeSessions.every((s) => s.mode == PracticeMode.free), isTrue);
        expect(randomSessions.every((s) => s.mode == PracticeMode.random), isTrue);
      });

      test('should filter sessions by difficulty level', () async {
        // Arrange
        final sessions = [
          _createTestSession(difficulty: DifficultyLevel.relaxed),
          _createTestSession(difficulty: DifficultyLevel.moderate),
          _createTestSession(difficulty: DifficultyLevel.relaxed),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final relaxedSessions = await repository.getSessionsByDifficulty(DifficultyLevel.relaxed);
        final moderateSessions = await repository.getSessionsByDifficulty(DifficultyLevel.moderate);

        // Assert
        expect(relaxedSessions.length, equals(2));
        expect(moderateSessions.length, equals(1));
        expect(relaxedSessions.every((s) => s.difficulty == DifficultyLevel.relaxed), isTrue);
        expect(moderateSessions.every((s) => s.difficulty == DifficultyLevel.moderate), isTrue);
      });

      test('should filter sessions by date range', () async {
        // Arrange
        final now = DateTime.now();
        final sessions = [
          _createTestSession(createdAt: now.subtract(const Duration(days: 5))),
          _createTestSession(createdAt: now.subtract(const Duration(days: 2))),
          _createTestSession(createdAt: now.subtract(const Duration(days: 1))),
          _createTestSession(createdAt: now),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final recentSessions = await repository.getSessionsByDateRange(
          now.subtract(const Duration(days: 3)),
          now,
        );

        // Assert
        expect(recentSessions.length, equals(3));
        expect(recentSessions.every((s) => 
          s.createdAt.isAfter(now.subtract(const Duration(days: 3))) ||
          s.createdAt.isAtSameMomentAs(now.subtract(const Duration(days: 3)))
        ), isTrue);
      });

      test('should get completed sessions only', () async {
        // Arrange
        final sessions = [
          _createTestSession(transcript: 'Test transcript', feedback: _createTestAnalysisResult()),
          _createTestSession(transcript: null, feedback: null),
          _createTestSession(transcript: 'Test transcript', feedback: _createTestAnalysisResult()),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final completedSessions = await repository.getCompletedSessions();

        // Assert
        expect(completedSessions.length, equals(2));
        expect(completedSessions.every((s) => s.isCompleted), isTrue);
      });

      test('should get incomplete sessions only', () async {
        // Arrange
        final sessions = [
          _createTestSession(transcript: 'Test transcript', feedback: _createTestAnalysisResult()),
          _createTestSession(transcript: null, feedback: null),
          _createTestSession(transcript: 'Test transcript', feedback: null),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final incompleteSessions = await repository.getIncompleteSession();

        // Assert
        expect(incompleteSessions.length, equals(2));
        expect(incompleteSessions.every((s) => !s.isCompleted), isTrue);
      });

      test('should search sessions by topic and transcript', () async {
        // Arrange
        final sessions = [
          _createTestSession(topic: 'Technology trends', transcript: 'AI is transforming industries'),
          _createTestSession(topic: 'Climate change', transcript: 'Global warming effects'),
          _createTestSession(topic: 'Sports', transcript: 'Football technology advances'),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final technologySessions = await repository.searchSessions('technology');
        final climateSessions = await repository.searchSessions('climate');

        // Assert
        expect(technologySessions.length, equals(2)); // Matches topic and transcript
        expect(climateSessions.length, equals(1));
      });
    });

    group('Aggregation Operations', () {
      test('should get session count by mode', () async {
        // Arrange
        final sessions = [
          _createTestSession(mode: PracticeMode.free),
          _createTestSession(mode: PracticeMode.free),
          _createTestSession(mode: PracticeMode.random),
          _createTestSession(mode: PracticeMode.bullet),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final countByMode = await repository.getSessionCountByMode();

        // Assert
        expect(countByMode[PracticeMode.free], equals(2));
        expect(countByMode[PracticeMode.random], equals(1));
        expect(countByMode[PracticeMode.bullet], equals(1));
        expect(countByMode[PracticeMode.debate], isNull);
      });

      test('should get total session count', () async {
        // Arrange
        final sessions = [
          _createTestSession(),
          _createTestSession(),
          _createTestSession(),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        // Act
        final totalCount = await repository.getTotalSessionCount();

        // Assert
        expect(totalCount, equals(3));
      });

      test('should check if session exists', () async {
        // Arrange
        final session = _createTestSession();
        await repository.saveSession(session);

        // Act
        final exists = await repository.sessionExists(session.id);
        final notExists = await repository.sessionExists('non-existent-id');

        // Assert
        expect(exists, isTrue);
        expect(notExists, isFalse);
      });
    });

    group('Batch Operations', () {
      test('should batch insert multiple sessions', () async {
        // Arrange
        final sessions = [
          _createTestSession(),
          _createTestSession(),
          _createTestSession(),
        ];

        // Act
        await repository.batchInsertSessions(sessions);

        // Assert
        final allSessions = await repository.getAllSessions();
        expect(allSessions.length, equals(3));
      });

      test('should batch delete multiple sessions', () async {
        // Arrange
        final sessions = [
          _createTestSession(),
          _createTestSession(),
          _createTestSession(),
        ];

        for (final session in sessions) {
          await repository.saveSession(session);
        }

        final sessionIds = sessions.map((s) => s.id).toList();

        // Act
        await repository.batchDeleteSessions(sessionIds);

        // Assert
        final allSessions = await repository.getAllSessions();
        expect(allSessions, isEmpty);
      });

      test('should handle empty batch operations', () async {
        // Act & Assert - Should not throw
        await repository.batchInsertSessions([]);
        await repository.batchDeleteSessions([]);
      });
    });
  });
}