import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/practice_session.dart';
import '../../../../shared/models/enums.dart';
import '../../../practice/data/services/practice_session_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/services/app_service_locator.dart';

part 'progress_providers.g.dart';

/// Provider for progress sessions (sessions with feedback for analytics)
@riverpod
Future<List<PracticeSession>> progressSessions(
  ProgressSessionsRef ref,
  ProgressTimeRange timeRange,
) async {
  try {
    Logger.info('Loading progress sessions for time range: $timeRange');
    
    final practiceService = ref.watch(practiceSessionServiceProvider);
    final since = _getDateForTimeRange(timeRange);
    
    final sessions = await practiceService.getSessionsForProgress(
      since: since,
      limit: timeRange == ProgressTimeRange.allTime ? null : 100,
    );
    
    Logger.info('Loaded ${sessions.length} progress sessions');
    return sessions;
  } catch (e) {
    Logger.error('Failed to load progress sessions', error: e);
    return [];
  }
}

/// Provider for progress statistics
@riverpod
Future<ProgressStatistics> progressStatistics(
  ProgressStatisticsRef ref,
  ProgressTimeRange timeRange,
) async {
  try {
    Logger.info('Calculating progress statistics for time range: $timeRange');
    
    final sessions = await ref.watch(progressSessionsProvider(timeRange).future);
    final completedSessions = sessions.where((s) => s.isCompleted).toList();
    
    if (completedSessions.isEmpty) {
      return const ProgressStatistics(
        totalSessions: 0,
        averageScore: 0.0,
        bestScore: 0,
        improvementTrend: 0.0,
        totalPracticeTime: Duration.zero,
        streakDays: 0,
        modeDistribution: {},
        difficultyDistribution: {},
        scoreHistory: [],
      );
    }

    // Calculate basic statistics
    final totalSessions = completedSessions.length;
    final scores = completedSessions.map((s) => s.feedback!.overallScore).toList();
    final averageScore = scores.reduce((a, b) => a + b) / scores.length;
    final bestScore = scores.reduce((a, b) => a > b ? a : b);
    
    // Calculate improvement trend (simple linear trend)
    final improvementTrend = _calculateImprovementTrend(completedSessions);
    
    // Calculate total practice time
    final totalPracticeTime = completedSessions
        .map((s) => s.duration.duration)
        .reduce((a, b) => a + b);
    
    // Calculate streak days
    final streakDays = _calculateStreakDays(completedSessions);
    
    // Calculate mode distribution
    final modeDistribution = <PracticeMode, int>{};
    for (final session in completedSessions) {
      modeDistribution[session.mode] = (modeDistribution[session.mode] ?? 0) + 1;
    }
    
    // Calculate difficulty distribution
    final difficultyDistribution = <DifficultyLevel, int>{};
    for (final session in completedSessions) {
      difficultyDistribution[session.difficulty] = 
          (difficultyDistribution[session.difficulty] ?? 0) + 1;
    }
    
    // Create score history (last 30 sessions or all if less)
    final recentSessions = completedSessions.take(30).toList();
    final scoreHistory = recentSessions
        .map((s) => ScoreDataPoint(
              date: s.createdAt,
              score: s.feedback!.overallScore,
              mode: s.mode,
            ))
        .toList();
    
    final statistics = ProgressStatistics(
      totalSessions: totalSessions,
      averageScore: averageScore,
      bestScore: bestScore,
      improvementTrend: improvementTrend,
      totalPracticeTime: totalPracticeTime,
      streakDays: streakDays,
      modeDistribution: modeDistribution,
      difficultyDistribution: difficultyDistribution,
      scoreHistory: scoreHistory,
    );
    
    Logger.info('Progress statistics calculated: $statistics');
    return statistics;
  } catch (e) {
    Logger.error('Failed to calculate progress statistics', error: e);
    return const ProgressStatistics(
      totalSessions: 0,
      averageScore: 0.0,
      bestScore: 0,
      improvementTrend: 0.0,
      totalPracticeTime: Duration.zero,
      streakDays: 0,
      modeDistribution: {},
      difficultyDistribution: {},
      scoreHistory: [],
    );
  }
}

/// Provider for detailed score analysis
@riverpod
Future<ScoreAnalysis> scoreAnalysis(
  ScoreAnalysisRef ref,
  ProgressTimeRange timeRange,
) async {
  try {
    Logger.info('Calculating score analysis for time range: $timeRange');
    
    final sessions = await ref.watch(progressSessionsProvider(timeRange).future);
    final completedSessions = sessions.where((s) => s.isCompleted).toList();
    
    if (completedSessions.isEmpty) {
      return const ScoreAnalysis(
        structureAverage: 0.0,
        clarityAverage: 0.0,
        fluencyAverage: 0.0,
        structureTrend: 0.0,
        clarityTrend: 0.0,
        fluencyTrend: 0.0,
        strongestArea: ScoreArea.structure,
        weakestArea: ScoreArea.structure,
      );
    }

    // Calculate averages for each score area
    final structureScores = completedSessions
        .map((s) => s.feedback!.structure.score)
        .toList();
    final clarityScores = completedSessions
        .map((s) => s.feedback!.clarity.score)
        .toList();
    final fluencyScores = completedSessions
        .map((s) => s.feedback!.fluency.score)
        .toList();
    
    final structureAverage = structureScores.reduce((a, b) => a + b) / structureScores.length;
    final clarityAverage = clarityScores.reduce((a, b) => a + b) / clarityScores.length;
    final fluencyAverage = fluencyScores.reduce((a, b) => a + b) / fluencyScores.length;
    
    // Calculate trends (simplified)
    final structureTrend = _calculateScoreTrend(structureScores);
    final clarityTrend = _calculateScoreTrend(clarityScores);
    final fluencyTrend = _calculateScoreTrend(fluencyScores);
    
    // Determine strongest and weakest areas
    final averages = {
      ScoreArea.structure: structureAverage,
      ScoreArea.clarity: clarityAverage,
      ScoreArea.fluency: fluencyAverage,
    };
    
    final strongestArea = averages.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
    final weakestArea = averages.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
    
    final analysis = ScoreAnalysis(
      structureAverage: structureAverage,
      clarityAverage: clarityAverage,
      fluencyAverage: fluencyAverage,
      structureTrend: structureTrend,
      clarityTrend: clarityTrend,
      fluencyTrend: fluencyTrend,
      strongestArea: strongestArea,
      weakestArea: weakestArea,
    );
    
    Logger.info('Score analysis calculated: $analysis');
    return analysis;
  } catch (e) {
    Logger.error('Failed to calculate score analysis', error: e);
    return const ScoreAnalysis(
      structureAverage: 0.0,
      clarityAverage: 0.0,
      fluencyAverage: 0.0,
      structureTrend: 0.0,
      clarityTrend: 0.0,
      fluencyTrend: 0.0,
      strongestArea: ScoreArea.structure,
      weakestArea: ScoreArea.structure,
    );
  }
}

/// Provider for progress goals
final progressGoalsProvider = StateProvider<ProgressGoals>((ref) {
  return const ProgressGoals();
});

/// Helper function to get date for time range
DateTime? _getDateForTimeRange(ProgressTimeRange timeRange) {
  final now = DateTime.now();
  switch (timeRange) {
    case ProgressTimeRange.week:
      return now.subtract(const Duration(days: 7));
    case ProgressTimeRange.month:
      return now.subtract(const Duration(days: 30));
    case ProgressTimeRange.threeMonths:
      return now.subtract(const Duration(days: 90));
    case ProgressTimeRange.year:
      return now.subtract(const Duration(days: 365));
    case ProgressTimeRange.allTime:
      return null;
  }
}

/// Calculate improvement trend (simplified linear regression)
double _calculateImprovementTrend(List<PracticeSession> sessions) {
  if (sessions.length < 2) return 0.0;
  
  final scores = sessions.map((s) => s.feedback!.overallScore.toDouble()).toList();
  final n = scores.length;
  
  // Simple trend calculation: (last score - first score) / number of sessions
  final firstScore = scores.first;
  final lastScore = scores.last;
  
  return (lastScore - firstScore) / n;
}

/// Calculate score trend for a specific area
double _calculateScoreTrend(List<int> scores) {
  if (scores.length < 2) return 0.0;
  
  final n = scores.length;
  final firstScore = scores.first.toDouble();
  final lastScore = scores.last.toDouble();
  
  return (lastScore - firstScore) / n;
}

/// Calculate practice streak in days
int _calculateStreakDays(List<PracticeSession> sessions) {
  if (sessions.isEmpty) return 0;
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  
  // Sort sessions by date (most recent first)
  final sortedSessions = sessions.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  
  int streakDays = 0;
  DateTime currentDate = today;
  
  for (final session in sortedSessions) {
    final sessionDate = DateTime(
      session.createdAt.year,
      session.createdAt.month,
      session.createdAt.day,
    );
    
    if (sessionDate == currentDate) {
      streakDays++;
      currentDate = currentDate.subtract(const Duration(days: 1));
    } else if (sessionDate.isBefore(currentDate)) {
      // Gap in practice, streak is broken
      break;
    }
  }
  
  return streakDays;
}

/// Progress time range options
enum ProgressTimeRange {
  week,
  month,
  threeMonths,
  year,
  allTime,
}

extension ProgressTimeRangeExtension on ProgressTimeRange {
  String get label {
    switch (this) {
      case ProgressTimeRange.week:
        return 'Última semana';
      case ProgressTimeRange.month:
        return 'Último mes';
      case ProgressTimeRange.threeMonths:
        return 'Últimos 3 meses';
      case ProgressTimeRange.year:
        return 'Último año';
      case ProgressTimeRange.allTime:
        return 'Todo el tiempo';
    }
  }
}

/// Score areas for analysis
enum ScoreArea {
  structure,
  clarity,
  fluency,
}

extension ScoreAreaExtension on ScoreArea {
  String get label {
    switch (this) {
      case ScoreArea.structure:
        return 'Estructura';
      case ScoreArea.clarity:
        return 'Claridad';
      case ScoreArea.fluency:
        return 'Fluidez';
    }
  }
}

/// Progress statistics
class ProgressStatistics {
  final int totalSessions;
  final double averageScore;
  final int bestScore;
  final double improvementTrend;
  final Duration totalPracticeTime;
  final int streakDays;
  final Map<PracticeMode, int> modeDistribution;
  final Map<DifficultyLevel, int> difficultyDistribution;
  final List<ScoreDataPoint> scoreHistory;

  const ProgressStatistics({
    required this.totalSessions,
    required this.averageScore,
    required this.bestScore,
    required this.improvementTrend,
    required this.totalPracticeTime,
    required this.streakDays,
    required this.modeDistribution,
    required this.difficultyDistribution,
    required this.scoreHistory,
  });

  @override
  String toString() {
    return 'ProgressStatistics(totalSessions: $totalSessions, averageScore: $averageScore, bestScore: $bestScore, improvementTrend: $improvementTrend, totalPracticeTime: $totalPracticeTime, streakDays: $streakDays)';
  }
}

/// Score analysis for detailed breakdown
class ScoreAnalysis {
  final double structureAverage;
  final double clarityAverage;
  final double fluencyAverage;
  final double structureTrend;
  final double clarityTrend;
  final double fluencyTrend;
  final ScoreArea strongestArea;
  final ScoreArea weakestArea;

  const ScoreAnalysis({
    required this.structureAverage,
    required this.clarityAverage,
    required this.fluencyAverage,
    required this.structureTrend,
    required this.clarityTrend,
    required this.fluencyTrend,
    required this.strongestArea,
    required this.weakestArea,
  });

  @override
  String toString() {
    return 'ScoreAnalysis(structureAverage: $structureAverage, clarityAverage: $clarityAverage, fluencyAverage: $fluencyAverage, strongestArea: $strongestArea, weakestArea: $weakestArea)';
  }
}

/// Data point for score history charts
class ScoreDataPoint {
  final DateTime date;
  final int score;
  final PracticeMode mode;

  const ScoreDataPoint({
    required this.date,
    required this.score,
    required this.mode,
  });

  @override
  String toString() {
    return 'ScoreDataPoint(date: $date, score: $score, mode: $mode)';
  }
}

/// Progress goals configuration
class ProgressGoals {
  final int? dailySessionsGoal;
  final int? weeklySessionsGoal;
  final int? targetScore;
  final Duration? dailyPracticeTimeGoal;

  const ProgressGoals({
    this.dailySessionsGoal,
    this.weeklySessionsGoal,
    this.targetScore,
    this.dailyPracticeTimeGoal,
  });

  ProgressGoals copyWith({
    int? dailySessionsGoal,
    int? weeklySessionsGoal,
    int? targetScore,
    Duration? dailyPracticeTimeGoal,
  }) {
    return ProgressGoals(
      dailySessionsGoal: dailySessionsGoal ?? this.dailySessionsGoal,
      weeklySessionsGoal: weeklySessionsGoal ?? this.weeklySessionsGoal,
      targetScore: targetScore ?? this.targetScore,
      dailyPracticeTimeGoal: dailyPracticeTimeGoal ?? this.dailyPracticeTimeGoal,
    );
  }

  @override
  String toString() {
    return 'ProgressGoals(dailySessionsGoal: $dailySessionsGoal, weeklySessionsGoal: $weeklySessionsGoal, targetScore: $targetScore, dailyPracticeTimeGoal: $dailyPracticeTimeGoal)';
  }
}