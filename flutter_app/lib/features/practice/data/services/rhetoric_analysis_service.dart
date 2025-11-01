import '../../../../core/network/gemini_api_client.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/models/models.dart';

/// Service for analyzing speech rhetoric quality using AI
class RhetoricAnalysisService {
  final GeminiApiClient _apiClient;

  RhetoricAnalysisService({
    required GeminiApiClient apiClient,
  }) : _apiClient = apiClient;

  /// Analyze speech for structure, clarity, and fluency scoring
  /// 
  /// Implements difficulty-based feedback adjustment logic and creates
  /// comprehensive analysis with filler word detection and pause analysis.
  Future<AnalysisResult> analyzeRhetoric({
    required String transcript,
    required DifficultyLevel difficulty,
    required PracticeMode mode,
    String? topic,
  }) async {
    try {
      Logger.info('Starting rhetoric analysis for ${mode.value} mode with ${difficulty.value} difficulty');
      
      if (transcript.trim().isEmpty) {
        throw const RhetoricAnalysisException('Transcript is empty');
      }

      // Validate input parameters
      _validateAnalysisParameters(transcript, difficulty, mode, topic);

      // Perform AI-powered rhetoric analysis
      final result = await _apiClient.analyzeRhetoric(
        transcript: transcript,
        difficulty: difficulty,
        mode: mode,
        topic: topic,
      );

      // Apply difficulty-based adjustments
      final adjustedResult = _applyDifficultyAdjustments(result, difficulty);

      // Enhance with additional analysis
      final enhancedResult = _enhanceAnalysisResult(adjustedResult, transcript, mode);

      Logger.info('Rhetoric analysis completed successfully with overall score: ${enhancedResult.overallScore}');
      return enhancedResult;
      
    } catch (e) {
      Logger.error('Rhetoric analysis service error: $e');
      
      if (e is RhetoricAnalysisException) {
        rethrow;
      }
      
      // Handle network and API exceptions
      if (e.toString().contains('timeout') || e.toString().contains('connection')) {
        throw const RhetoricAnalysisException('Network error during analysis. Please check your connection.');
      }
      
      if (e.toString().contains('authentication') || e.toString().contains('401')) {
        throw const RhetoricAnalysisException('Authentication failed. Please check your API configuration.');
      }
      
      if (e.toString().contains('rate limit') || e.toString().contains('429')) {
        throw const RhetoricAnalysisException('Too many requests. Please try again in a moment.');
      }
      
      throw RhetoricAnalysisException('Analysis failed: ${e.toString()}');
    }
  }

  /// Validate analysis parameters
  void _validateAnalysisParameters(
    String transcript,
    DifficultyLevel difficulty,
    PracticeMode mode,
    String? topic,
  ) {
    if (transcript.trim().length < 10) {
      throw const RhetoricAnalysisException('Transcript too short for meaningful analysis');
    }

    if (mode == PracticeMode.free && (topic == null || topic.trim().isEmpty)) {
      throw const RhetoricAnalysisException('Topic is required for free speech mode');
    }

    // Check for minimum word count based on mode
    final wordCount = transcript.split(RegExp(r'\s+')).length;
    final minWords = _getMinimumWordCount(mode);
    
    if (wordCount < minWords) {
      throw RhetoricAnalysisException(
        'Speech too short. Minimum $minWords words required for ${mode.value} mode analysis.'
      );
    }
  }

  /// Get minimum word count for different practice modes
  int _getMinimumWordCount(PracticeMode mode) {
    switch (mode) {
      case PracticeMode.free:
        return 50;
      case PracticeMode.random:
        return 30;
      case PracticeMode.bullet:
        return 25;
      case PracticeMode.debate:
        return 40;
      case PracticeMode.explanation:
        return 35;
    }
  }

  /// Apply difficulty-based feedback adjustments
  AnalysisResult _applyDifficultyAdjustments(
    AnalysisResult result,
    DifficultyLevel difficulty,
  ) {
    switch (difficulty) {
      case DifficultyLevel.relaxed:
        return _applyRelaxedAdjustments(result);
      case DifficultyLevel.moderate:
        return result; // No adjustments for moderate
      case DifficultyLevel.demanding:
        return _applyDemandingAdjustments(result);
    }
  }

  /// Apply relaxed difficulty adjustments (more encouraging)
  AnalysisResult _applyRelaxedAdjustments(AnalysisResult result) {
    // Boost scores slightly for encouragement
    final scoreBoost = 5;
    
    return AnalysisResult(
      overallScore: (result.overallScore + scoreBoost).clamp(0, 100),
      structure: ScoreDetail(
        score: (result.structure.score + scoreBoost).clamp(0, 100),
        feedback: _makeMoreEncouraging(result.structure.feedback),
      ),
      clarity: ScoreDetail(
        score: (result.clarity.score + scoreBoost).clamp(0, 100),
        feedback: _makeMoreEncouraging(result.clarity.feedback),
      ),
      fluency: ScoreDetail(
        score: (result.fluency.score + scoreBoost).clamp(0, 100),
        feedback: _makeMoreEncouraging(result.fluency.feedback),
      ),
      fillerWords: result.fillerWords,
      pauses: result.pauses,
      suggestions: _makeMoreEncouragingSuggestions(result.suggestions),
    );
  }

  /// Apply demanding difficulty adjustments (more critical)
  AnalysisResult _applyDemandingAdjustments(AnalysisResult result) {
    // Apply stricter scoring
    final scorePenalty = 3;
    
    return AnalysisResult(
      overallScore: (result.overallScore - scorePenalty).clamp(0, 100),
      structure: ScoreDetail(
        score: (result.structure.score - scorePenalty).clamp(0, 100),
        feedback: _makeMoreCritical(result.structure.feedback),
      ),
      clarity: ScoreDetail(
        score: (result.clarity.score - scorePenalty).clamp(0, 100),
        feedback: _makeMoreCritical(result.clarity.feedback),
      ),
      fluency: ScoreDetail(
        score: (result.fluency.score - scorePenalty).clamp(0, 100),
        feedback: _makeMoreCritical(result.fluency.feedback),
      ),
      fillerWords: result.fillerWords,
      pauses: result.pauses,
      suggestions: _addMoreDetailedSuggestions(result.suggestions),
    );
  }

  /// Make feedback more encouraging for relaxed difficulty
  String _makeMoreEncouraging(String feedback) {
    // Add positive reinforcement phrases
    final encouragingPhrases = [
      'Great job on',
      'You did well with',
      'Nice work on',
      'Good effort in',
    ];
    
    if (!feedback.toLowerCase().contains('good') && 
        !feedback.toLowerCase().contains('great') &&
        !feedback.toLowerCase().contains('nice')) {
      final phrase = encouragingPhrases[feedback.hashCode % encouragingPhrases.length];
      return '$phrase your speech. $feedback';
    }
    
    return feedback;
  }

  /// Make feedback more encouraging for suggestions list
  List<String> _makeMoreEncouragingSuggestions(List<String> suggestions) {
    return suggestions.map((suggestion) {
      if (!suggestion.toLowerCase().startsWith('try') && 
          !suggestion.toLowerCase().startsWith('consider')) {
        return 'Consider $suggestion';
      }
      return suggestion;
    }).toList();
  }

  /// Make feedback more critical for demanding difficulty
  String _makeMoreCritical(String feedback) {
    // Add more specific improvement areas
    final criticalPhrases = [
      'needs improvement',
      'requires more work',
      'could be enhanced',
      'should be developed further',
    ];
    
    if (!feedback.toLowerCase().contains('improve') && 
        !feedback.toLowerCase().contains('enhance') &&
        !feedback.toLowerCase().contains('develop')) {
      final phrase = criticalPhrases[feedback.hashCode % criticalPhrases.length];
      return '$feedback This area $phrase.';
    }
    
    return feedback;
  }

  /// Add more detailed suggestions for demanding difficulty
  List<String> _addMoreDetailedSuggestions(List<String> suggestions) {
    final additionalSuggestions = [
      'Practice with a metronome to improve speech rhythm',
      'Record yourself daily to track progress',
      'Focus on breath control between sentences',
      'Use more varied vocabulary to enhance expression',
    ];
    
    final enhanced = List<String>.from(suggestions);
    
    // Add 1-2 additional suggestions if we have fewer than 5
    if (enhanced.length < 5) {
      final needed = 5 - enhanced.length;
      for (int i = 0; i < needed && i < additionalSuggestions.length; i++) {
        enhanced.add(additionalSuggestions[i]);
      }
    }
    
    return enhanced;
  }

  /// Enhance analysis result with additional insights
  AnalysisResult _enhanceAnalysisResult(
    AnalysisResult result,
    String transcript,
    PracticeMode mode,
  ) {
    // Add mode-specific enhancements
    final enhancedSuggestions = _addModeSpecificSuggestions(
      result.suggestions,
      mode,
      result,
    );

    // Adjust filler words analysis based on speech length
    final adjustedFillerWords = _adjustFillerWordsAnalysis(
      result.fillerWords,
      transcript,
    );

    return AnalysisResult(
      overallScore: result.overallScore,
      structure: result.structure,
      clarity: result.clarity,
      fluency: result.fluency,
      fillerWords: adjustedFillerWords,
      pauses: result.pauses,
      suggestions: enhancedSuggestions,
    );
  }

  /// Add mode-specific suggestions
  List<String> _addModeSpecificSuggestions(
    List<String> suggestions,
    PracticeMode mode,
    AnalysisResult result,
  ) {
    final modeSpecific = <String>[];
    
    switch (mode) {
      case PracticeMode.free:
        if (result.structure.score < 70) {
          modeSpecific.add('For free speech, create a simple outline: introduction, main points, conclusion');
        }
        break;
        
      case PracticeMode.random:
        if (result.clarity.score < 70) {
          modeSpecific.add('With random topics, take a moment to organize your thoughts before speaking');
        }
        break;
        
      case PracticeMode.bullet:
        if (result.structure.score < 70) {
          modeSpecific.add('Address each bullet point clearly and transition smoothly between them');
        }
        break;
        
      case PracticeMode.debate:
        if (result.structure.score < 80) {
          modeSpecific.add('In debates, present your argument, provide evidence, and address counterpoints');
        }
        break;
        
      case PracticeMode.explanation:
        if (result.clarity.score < 75) {
          modeSpecific.add('For explanations, use examples and analogies to make complex ideas clearer');
        }
        break;
    }
    
    return [...suggestions, ...modeSpecific];
  }

  /// Adjust filler words analysis based on speech characteristics
  FillerWordsAnalysis _adjustFillerWordsAnalysis(
    FillerWordsAnalysis original,
    String transcript,
  ) {
    final wordCount = transcript.split(RegExp(r'\s+')).length;
    final fillerRatio = original.count / wordCount;
    
    // If filler ratio is very low, it might be due to transcription limitations
    if (fillerRatio < 0.01 && wordCount > 100) {
      return FillerWordsAnalysis(
        count: original.count,
        examples: [
          ...original.examples,
          if (original.examples.isEmpty) 'No significant filler words detected'
        ],
      );
    }
    
    return original;
  }

  /// Get analysis insights based on results
  List<String> getAnalysisInsights(AnalysisResult result) {
    final insights = <String>[];
    
    // Overall performance insight
    if (result.overallScore >= 80) {
      insights.add('Excellent overall performance! You demonstrate strong speaking skills.');
    } else if (result.overallScore >= 60) {
      insights.add('Good performance with room for improvement in specific areas.');
    } else {
      insights.add('Focus on fundamental speaking skills to improve your overall performance.');
    }
    
    // Specific area insights
    final scores = [
      ('structure', result.structure.score),
      ('clarity', result.clarity.score),
      ('fluency', result.fluency.score),
    ];
    
    final strongestArea = scores.reduce((a, b) => a.$2 > b.$2 ? a : b);
    final weakestArea = scores.reduce((a, b) => a.$2 < b.$2 ? a : b);
    
    insights.add('Your strongest area is ${strongestArea.$1} (${strongestArea.$2}/100)');
    insights.add('Focus on improving ${weakestArea.$1} (${weakestArea.$2}/100)');
    
    // Filler words insight
    if (result.fillerWords.count > 10) {
      insights.add('Consider reducing filler words to improve speech fluency');
    } else if (result.fillerWords.count == 0) {
      insights.add('Great job maintaining clean speech without filler words!');
    }
    
    return insights;
  }
}

/// Exception thrown when rhetoric analysis fails
class RhetoricAnalysisException implements Exception {
  final String message;
  
  const RhetoricAnalysisException(this.message);
  
  @override
  String toString() => 'RhetoricAnalysisException: $message';
}

/// Configuration for rhetoric analysis
class AnalysisConfiguration {
  final bool enableFillerWordDetection;
  final bool enablePauseAnalysis;
  final bool enableModeSpecificFeedback;
  final double minimumConfidenceThreshold;
  
  const AnalysisConfiguration({
    this.enableFillerWordDetection = true,
    this.enablePauseAnalysis = true,
    this.enableModeSpecificFeedback = true,
    this.minimumConfidenceThreshold = 0.7,
  });
}