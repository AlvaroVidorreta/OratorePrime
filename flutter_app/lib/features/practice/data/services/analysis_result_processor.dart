import '../../../../core/utils/logger.dart';
import '../../../../shared/models/models.dart';

/// Service for processing and validating AI analysis results
class AnalysisResultProcessor {
  
  /// Parse and validate AI response data
  /// 
  /// Ensures the analysis result meets quality standards and contains
  /// all required fields with valid data.
  AnalysisResult processAnalysisResult(
    Map<String, dynamic> rawData, {
    required String transcript,
    required PracticeMode mode,
    required DifficultyLevel difficulty,
  }) {
    try {
      Logger.info('Processing analysis result data');
      
      // Validate raw data structure
      _validateRawData(rawData);
      
      // Parse individual components
      final overallScore = _parseOverallScore(rawData['overallScore']);
      final structure = _parseScoreDetail(rawData['structure'], 'structure');
      final clarity = _parseScoreDetail(rawData['clarity'], 'clarity');
      final fluency = _parseScoreDetail(rawData['fluency'], 'fluency');
      final suggestions = _parseSuggestions(rawData['suggestions']);
      
      // Generate additional analysis
      final fillerWords = _generateFillerWordsAnalysis(transcript);
      final pauses = _generatePauseAnalysis(transcript);
      
      // Create initial result
      var result = AnalysisResult(
        overallScore: overallScore,
        structure: structure,
        clarity: clarity,
        fluency: fluency,
        fillerWords: fillerWords,
        pauses: pauses,
        suggestions: suggestions,
      );
      
      // Apply quality assurance checks
      result = _applyQualityAssurance(result, transcript, mode, difficulty);
      
      // Generate comprehensive feedback
      result = _enhanceWithComprehensiveFeedback(result, mode, difficulty);
      
      Logger.info('Analysis result processing completed successfully');
      return result;
      
    } catch (e) {
      Logger.error('Analysis result processing failed: $e');
      throw AnalysisProcessingException('Failed to process analysis result: ${e.toString()}');
    }
  }

  /// Validate the structure of raw analysis data
  void _validateRawData(Map<String, dynamic> data) {
    final requiredFields = ['overallScore', 'structure', 'clarity', 'fluency', 'suggestions'];
    
    for (final field in requiredFields) {
      if (!data.containsKey(field)) {
        throw AnalysisProcessingException('Missing required field: $field');
      }
    }
    
    // Validate nested structure fields
    for (final scoreField in ['structure', 'clarity', 'fluency']) {
      final scoreData = data[scoreField];
      if (scoreData is! Map<String, dynamic>) {
        throw AnalysisProcessingException('Invalid format for $scoreField');
      }
      
      if (!scoreData.containsKey('score') || !scoreData.containsKey('feedback')) {
        throw AnalysisProcessingException('Missing score or feedback in $scoreField');
      }
    }
    
    if (data['suggestions'] is! List) {
      throw AnalysisProcessingException('Suggestions must be a list');
    }
  }

  /// Parse and validate overall score
  int _parseOverallScore(dynamic scoreData) {
    if (scoreData is int) {
      return scoreData.clamp(0, 100);
    } else if (scoreData is double) {
      return scoreData.round().clamp(0, 100);
    } else if (scoreData is String) {
      final parsed = int.tryParse(scoreData);
      if (parsed != null) {
        return parsed.clamp(0, 100);
      }
    }
    
    throw AnalysisProcessingException('Invalid overall score format: $scoreData');
  }

  /// Parse and validate score detail
  ScoreDetail _parseScoreDetail(dynamic data, String fieldName) {
    if (data is! Map<String, dynamic>) {
      throw AnalysisProcessingException('Invalid $fieldName data format');
    }
    
    final score = _parseScore(data['score'], fieldName);
    final feedback = _parseFeedback(data['feedback'], fieldName);
    
    return ScoreDetail(score: score, feedback: feedback);
  }

  /// Parse individual score value
  int _parseScore(dynamic scoreData, String fieldName) {
    if (scoreData is int) {
      return scoreData.clamp(0, 100);
    } else if (scoreData is double) {
      return scoreData.round().clamp(0, 100);
    } else if (scoreData is String) {
      final parsed = int.tryParse(scoreData);
      if (parsed != null) {
        return parsed.clamp(0, 100);
      }
    }
    
    throw AnalysisProcessingException('Invalid score format for $fieldName: $scoreData');
  }

  /// Parse and validate feedback text
  String _parseFeedback(dynamic feedbackData, String fieldName) {
    if (feedbackData is String) {
      final cleaned = feedbackData.trim();
      if (cleaned.isEmpty) {
        throw AnalysisProcessingException('Empty feedback for $fieldName');
      }
      return cleaned;
    }
    
    throw AnalysisProcessingException('Invalid feedback format for $fieldName: $feedbackData');
  }

  /// Parse suggestions list
  List<String> _parseSuggestions(dynamic suggestionsData) {
    if (suggestionsData is! List) {
      throw AnalysisProcessingException('Suggestions must be a list');
    }
    
    final suggestions = <String>[];
    for (final item in suggestionsData) {
      if (item is String) {
        final cleaned = item.trim();
        if (cleaned.isNotEmpty) {
          suggestions.add(cleaned);
        }
      }
    }
    
    if (suggestions.isEmpty) {
      throw AnalysisProcessingException('No valid suggestions found');
    }
    
    return suggestions;
  }

  /// Generate filler words analysis from transcript
  FillerWordsAnalysis _generateFillerWordsAnalysis(String transcript) {
    final fillerPatterns = [
      RegExp(r'\beh+\b', caseSensitive: false),
      RegExp(r'\bum+\b', caseSensitive: false),
      RegExp(r'\buh+\b', caseSensitive: false),
      RegExp(r'\bah+\b', caseSensitive: false),
      RegExp(r'\ber+\b', caseSensitive: false),
      RegExp(r'\blike\b', caseSensitive: false),
      RegExp(r'\byou know\b', caseSensitive: false),
      RegExp(r'\bbasically\b', caseSensitive: false),
      RegExp(r'\bactually\b', caseSensitive: false),
      RegExp(r'\bsort of\b', caseSensitive: false),
      RegExp(r'\bkind of\b', caseSensitive: false),
    ];

    final found = <String>[];
    final uniqueFillers = <String>{};

    for (final pattern in fillerPatterns) {
      final matches = pattern.allMatches(transcript);
      for (final match in matches) {
        final filler = match.group(0)!;
        found.add(filler);
        uniqueFillers.add(filler.toLowerCase());
      }
    }

    return FillerWordsAnalysis(
      count: found.length,
      examples: uniqueFillers.take(5).toList(),
    );
  }

  /// Generate pause analysis from transcript
  PauseAnalysis _generatePauseAnalysis(String transcript) {
    final sentences = transcript
        .split(RegExp(r'[.!?]+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    
    final words = transcript
        .split(RegExp(r'\s+'))
        .where((w) => w.trim().isNotEmpty)
        .toList();

    if (words.isEmpty) {
      return const PauseAnalysis(longPausesCount: 0, averageGapSeconds: 0);
    }

    // Estimate long pauses based on sentence structure
    final longPausesCount = (sentences.length - (words.length / 15).floor())
        .clamp(0, double.infinity)
        .toInt();
    
    // Estimate average gap based on speech density
    final averageWordsPerSentence = words.length / sentences.length.clamp(1, double.infinity);
    final estimatedGap = averageWordsPerSentence > 20 ? 0.8 : 0.5;

    return PauseAnalysis(
      longPausesCount: longPausesCount,
      averageGapSeconds: (estimatedGap * 10).round() / 10,
    );
  }

  /// Apply quality assurance checks and corrections
  AnalysisResult _applyQualityAssurance(
    AnalysisResult result,
    String transcript,
    PracticeMode mode,
    DifficultyLevel difficulty,
  ) {
    // Validate score consistency
    final scores = [result.structure.score, result.clarity.score, result.fluency.score];
    final calculatedOverall = (scores.reduce((a, b) => a + b) / scores.length).round();
    
    // Allow some variance but correct major inconsistencies
    final scoreDifference = (result.overallScore - calculatedOverall).abs();
    final adjustedOverallScore = scoreDifference > 15 
        ? calculatedOverall 
        : result.overallScore;

    // Ensure minimum feedback quality
    final enhancedStructure = _enhanceScoreDetail(result.structure, 'structure', transcript);
    final enhancedClarity = _enhanceScoreDetail(result.clarity, 'clarity', transcript);
    final enhancedFluency = _enhanceScoreDetail(result.fluency, 'fluency', transcript);

    // Validate suggestions quality
    final enhancedSuggestions = _enhanceSuggestions(result.suggestions, result, mode);

    return AnalysisResult(
      overallScore: adjustedOverallScore,
      structure: enhancedStructure,
      clarity: enhancedClarity,
      fluency: enhancedFluency,
      fillerWords: result.fillerWords,
      pauses: result.pauses,
      suggestions: enhancedSuggestions,
    );
  }

  /// Enhance score detail with additional context
  ScoreDetail _enhanceScoreDetail(ScoreDetail detail, String aspect, String transcript) {
    var feedback = detail.feedback;
    
    // Ensure feedback has minimum length and quality
    if (feedback.length < 20) {
      feedback = _generateFallbackFeedback(aspect, detail.score, transcript);
    }
    
    // Ensure feedback is constructive
    if (!feedback.toLowerCase().contains('improve') && 
        !feedback.toLowerCase().contains('good') &&
        !feedback.toLowerCase().contains('consider') &&
        detail.score < 80) {
      feedback += ' Consider practicing this area for improvement.';
    }
    
    return ScoreDetail(score: detail.score, feedback: feedback);
  }

  /// Generate fallback feedback for insufficient AI responses
  String _generateFallbackFeedback(String aspect, int score, String transcript) {
    final wordCount = transcript.split(RegExp(r'\s+')).length;
    
    switch (aspect) {
      case 'structure':
        if (score >= 80) {
          return 'Your speech demonstrates good organization and logical flow.';
        } else if (score >= 60) {
          return 'Your speech has some structure but could benefit from clearer organization.';
        } else {
          return 'Focus on creating a clear introduction, main points, and conclusion.';
        }
        
      case 'clarity':
        if (score >= 80) {
          return 'Your message is clear and easy to understand.';
        } else if (score >= 60) {
          return 'Your speech is generally clear but some points could be explained better.';
        } else {
          return 'Work on expressing your ideas more clearly and concisely.';
        }
        
      case 'fluency':
        if (score >= 80) {
          return 'Your speech flows naturally with good rhythm and pace.';
        } else if (score >= 60) {
          return 'Your speech has good moments but could be more consistent in flow.';
        } else {
          return 'Practice speaking more smoothly and maintaining consistent pace.';
        }
        
      default:
        return 'This aspect of your speech shows room for improvement with practice.';
    }
  }

  /// Enhance suggestions with additional actionable advice
  List<String> _enhanceSuggestions(
    List<String> suggestions,
    AnalysisResult result,
    PracticeMode mode,
  ) {
    final enhanced = List<String>.from(suggestions);
    
    // Ensure minimum number of suggestions
    if (enhanced.length < 3) {
      enhanced.addAll(_generateAdditionalSuggestions(result, mode));
    }
    
    // Ensure suggestions are actionable
    for (int i = 0; i < enhanced.length; i++) {
      if (!_isActionableSuggestion(enhanced[i])) {
        enhanced[i] = _makeActionable(enhanced[i]);
      }
    }
    
    return enhanced.take(5).toList(); // Limit to 5 suggestions
  }

  /// Generate additional suggestions based on analysis
  List<String> _generateAdditionalSuggestions(AnalysisResult result, PracticeMode mode) {
    final suggestions = <String>[];
    
    // Score-based suggestions
    if (result.structure.score < 70) {
      suggestions.add('Create an outline before speaking to improve organization');
    }
    
    if (result.clarity.score < 70) {
      suggestions.add('Speak more slowly and pause between key points');
    }
    
    if (result.fluency.score < 70) {
      suggestions.add('Practice reading aloud daily to improve speech flow');
    }
    
    // Filler words suggestions
    if (result.fillerWords.count > 5) {
      suggestions.add('Practice pausing instead of using filler words');
    }
    
    // Mode-specific suggestions
    switch (mode) {
      case PracticeMode.free:
        suggestions.add('For free speech, practice with different topics daily');
        break;
      case PracticeMode.debate:
        suggestions.add('Structure your arguments with evidence and counterpoints');
        break;
      case PracticeMode.explanation:
        suggestions.add('Use examples and analogies to clarify complex ideas');
        break;
      default:
        suggestions.add('Regular practice will help improve all aspects of your speaking');
    }
    
    return suggestions;
  }

  /// Check if suggestion is actionable
  bool _isActionableSuggestion(String suggestion) {
    final actionWords = ['practice', 'try', 'consider', 'focus', 'work', 'improve', 'use'];
    return actionWords.any((word) => suggestion.toLowerCase().contains(word));
  }

  /// Make suggestion more actionable
  String _makeActionable(String suggestion) {
    if (suggestion.toLowerCase().startsWith('you')) {
      return 'Try to ${suggestion.substring(4).toLowerCase()}';
    }
    return 'Consider $suggestion';
  }

  /// Enhance with comprehensive feedback generation
  AnalysisResult _enhanceWithComprehensiveFeedback(
    AnalysisResult result,
    PracticeMode mode,
    DifficultyLevel difficulty,
  ) {
    // Add performance metrics context
    final enhancedSuggestions = _addPerformanceContext(result.suggestions, result);
    
    return AnalysisResult(
      overallScore: result.overallScore,
      structure: result.structure,
      clarity: result.clarity,
      fluency: result.fluency,
      fillerWords: result.fillerWords,
      pauses: result.pauses,
      suggestions: enhancedSuggestions,
    );
  }

  /// Add performance context to suggestions
  List<String> _addPerformanceContext(List<String> suggestions, AnalysisResult result) {
    final contextual = List<String>.from(suggestions);
    
    // Add overall performance context
    if (result.overallScore >= 80) {
      contextual.insert(0, 'Great job! Your overall performance is strong. Focus on these refinements:');
    } else if (result.overallScore >= 60) {
      contextual.insert(0, 'Good progress! Here are key areas to improve your speaking:');
    } else {
      contextual.insert(0, 'Keep practicing! Focus on these fundamental areas:');
    }
    
    return contextual;
  }

  /// Calculate performance metrics
  Map<String, dynamic> calculatePerformanceMetrics(AnalysisResult result, String transcript) {
    final wordCount = transcript.split(RegExp(r'\s+')).length;
    final sentenceCount = transcript.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).length;
    
    return {
      'wordCount': wordCount,
      'sentenceCount': sentenceCount,
      'averageWordsPerSentence': sentenceCount > 0 ? (wordCount / sentenceCount).round() : 0,
      'fillerWordRatio': wordCount > 0 ? (result.fillerWords.count / wordCount * 100).round() : 0,
      'scoreDistribution': {
        'structure': result.structure.score,
        'clarity': result.clarity.score,
        'fluency': result.fluency.score,
      },
      'overallGrade': _calculateGrade(result.overallScore),
    };
  }

  /// Calculate letter grade from score
  String _calculateGrade(int score) {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }
}

/// Exception thrown when analysis result processing fails
class AnalysisProcessingException implements Exception {
  final String message;
  
  const AnalysisProcessingException(this.message);
  
  @override
  String toString() => 'AnalysisProcessingException: $message';
}