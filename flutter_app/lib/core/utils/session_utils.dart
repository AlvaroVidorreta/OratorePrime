import 'dart:math';
import '../constants/app_constants.dart';
import 'logger.dart';

/// Utilities for handling practice session data and calculations
class SessionUtils {
  /// Generate a unique session ID
  static String generateSessionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(999999);
    return '${timestamp}_$random';
  }

  /// Calculate overall score from individual component scores
  static int calculateOverallScore({
    required int structureScore,
    required int clarityScore,
    required int fluencyScore,
  }) {
    // Weighted average: structure 30%, clarity 35%, fluency 35%
    final weightedScore = (structureScore * 0.3) + 
                         (clarityScore * 0.35) + 
                         (fluencyScore * 0.35);
    
    return weightedScore.round().clamp(AppConstants.minScore, AppConstants.maxScore);
  }

  /// Get score description based on value
  static String getScoreDescription(int score) {
    if (score >= AppConstants.excellentThreshold) return 'Excellent';
    if (score >= AppConstants.goodThreshold) return 'Good';
    if (score >= AppConstants.fairThreshold) return 'Fair';
    if (score >= AppConstants.improvementThreshold) return 'Needs Improvement';
    return 'Poor';
  }

  /// Get improvement suggestions based on scores
  static List<String> getImprovementSuggestions({
    required int structureScore,
    required int clarityScore,
    required int fluencyScore,
    required String difficulty,
  }) {
    final suggestions = <String>[];
    
    // Structure suggestions
    if (structureScore < AppConstants.goodThreshold) {
      suggestions.addAll([
        'Work on organizing your thoughts with clear introduction, body, and conclusion',
        'Practice using transition words to connect your ideas',
        'Try outlining your main points before speaking',
      ]);
    }
    
    // Clarity suggestions
    if (clarityScore < AppConstants.goodThreshold) {
      suggestions.addAll([
        'Focus on speaking more slowly and clearly',
        'Practice articulating each word distinctly',
        'Work on reducing mumbling or unclear pronunciation',
      ]);
    }
    
    // Fluency suggestions
    if (fluencyScore < AppConstants.goodThreshold) {
      suggestions.addAll([
        'Practice reducing filler words like "um", "uh", and "like"',
        'Work on maintaining steady speech rhythm',
        'Try to minimize long pauses between thoughts',
      ]);
    }
    
    // Difficulty-specific suggestions
    if (difficulty == 'demanding' && (structureScore + clarityScore + fluencyScore) / 3 < AppConstants.excellentThreshold) {
      suggestions.add('Consider practicing with easier difficulty levels to build confidence');
    }
    
    // Limit to 5 suggestions maximum
    return suggestions.take(5).toList();
  }

  /// Calculate practice streak from session dates
  static int calculatePracticeStreak(List<DateTime> sessionDates) {
    if (sessionDates.isEmpty) return 0;
    
    // Sort dates in descending order
    final sortedDates = sessionDates.toList()
      ..sort((a, b) => b.compareTo(a));
    
    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    for (final sessionDate in sortedDates) {
      final daysDifference = currentDate.difference(sessionDate).inDays;
      
      if (daysDifference <= 1) {
        streak++;
        currentDate = sessionDate;
      } else {
        break;
      }
    }
    
    return streak;
  }

  /// Get practice frequency description
  static String getPracticeFrequency(List<DateTime> sessionDates, {int days = 30}) {
    if (sessionDates.isEmpty) return 'No practice sessions';
    
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final recentSessions = sessionDates.where((date) => date.isAfter(cutoffDate)).length;
    
    if (recentSessions == 0) return 'No recent practice';
    
    final averagePerWeek = (recentSessions / days * 7).round();
    
    if (averagePerWeek >= 7) return 'Daily practice';
    if (averagePerWeek >= 4) return 'Regular practice';
    if (averagePerWeek >= 2) return 'Occasional practice';
    return 'Infrequent practice';
  }

  /// Calculate improvement trend from recent scores
  static String getImprovementTrend(List<int> recentScores) {
    if (recentScores.length < 2) return 'Not enough data';
    
    // Take last 5 scores for trend analysis
    final scores = recentScores.take(5).toList();
    if (scores.length < 2) return 'Not enough data';
    
    // Calculate simple linear trend
    double sum = 0;
    for (int i = 0; i < scores.length; i++) {
      sum += scores[i] * (i + 1);
    }
    
    final average = scores.reduce((a, b) => a + b) / scores.length;
    final trend = (sum / scores.length) - (average * (scores.length + 1) / 2);
    
    if (trend > 2) return 'Improving';
    if (trend < -2) return 'Declining';
    return 'Stable';
  }

  /// Validate practice session data
  static bool isValidSessionData({
    required String mode,
    required int duration,
    required String difficulty,
    String? topic,
  }) {
    // Validate mode
    if (!AppConstants.practiceModes.contains(mode)) {
      Logger.warning('Invalid practice mode: $mode');
      return false;
    }
    
    // Validate duration
    if (!AppConstants.practiceDurations.contains(duration)) {
      Logger.warning('Invalid practice duration: $duration');
      return false;
    }
    
    // Validate difficulty
    if (!AppConstants.difficultyLevels.contains(difficulty)) {
      Logger.warning('Invalid difficulty level: $difficulty');
      return false;
    }
    
    // Validate topic for free speech mode
    if (mode == 'free') {
      if (topic == null || topic.trim().isEmpty) {
        Logger.warning('Topic required for free speech mode');
        return false;
      }
      
      if (topic.length < AppConstants.minTopicLength || 
          topic.length > AppConstants.maxTopicLength) {
        Logger.warning('Invalid topic length: ${topic.length}');
        return false;
      }
    }
    
    return true;
  }

  /// Get random practice topic suggestions
  static List<String> getRandomTopicSuggestions() {
    final topics = [
      'The importance of education in modern society',
      'Climate change and environmental protection',
      'The role of technology in our daily lives',
      'Benefits and challenges of remote work',
      'The impact of social media on communication',
      'Healthy lifestyle and wellness habits',
      'The future of artificial intelligence',
      'Cultural diversity and inclusion',
      'Sustainable living and green practices',
      'The power of positive thinking',
      'Innovation and entrepreneurship',
      'Work-life balance in the digital age',
      'The importance of mental health awareness',
      'Travel and cultural exchange',
      'The evolution of communication methods',
    ];
    
    topics.shuffle();
    return topics.take(5).toList();
  }
}