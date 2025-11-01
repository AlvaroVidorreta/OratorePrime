import 'package:json_annotation/json_annotation.dart';

part 'analysis_result.g.dart';

/// Represents detailed feedback for a specific aspect of speech analysis
@JsonSerializable()
class ScoreDetail {
  final int score;
  final String feedback;

  const ScoreDetail({
    required this.score,
    required this.feedback,
  });

  factory ScoreDetail.fromJson(Map<String, dynamic> json) =>
      _$ScoreDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ScoreDetailToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScoreDetail &&
          runtimeType == other.runtimeType &&
          score == other.score &&
          feedback == other.feedback;

  @override
  int get hashCode => score.hashCode ^ feedback.hashCode;

  @override
  String toString() => 'ScoreDetail(score: $score, feedback: $feedback)';
}

/// Analysis of filler words usage in speech
@JsonSerializable()
class FillerWordsAnalysis {
  final int count;
  final List<String> examples;

  const FillerWordsAnalysis({
    required this.count,
    required this.examples,
  });

  factory FillerWordsAnalysis.fromJson(Map<String, dynamic> json) =>
      _$FillerWordsAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$FillerWordsAnalysisToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FillerWordsAnalysis &&
          runtimeType == other.runtimeType &&
          count == other.count &&
          examples.toString() == other.examples.toString();

  @override
  int get hashCode => count.hashCode ^ examples.hashCode;

  @override
  String toString() => 'FillerWordsAnalysis(count: $count, examples: $examples)';
}

/// Analysis of pauses and speech rhythm
@JsonSerializable()
class PauseAnalysis {
  final int longPausesCount;
  final double averageGapSeconds;

  const PauseAnalysis({
    required this.longPausesCount,
    required this.averageGapSeconds,
  });

  factory PauseAnalysis.fromJson(Map<String, dynamic> json) =>
      _$PauseAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$PauseAnalysisToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PauseAnalysis &&
          runtimeType == other.runtimeType &&
          longPausesCount == other.longPausesCount &&
          averageGapSeconds == other.averageGapSeconds;

  @override
  int get hashCode => longPausesCount.hashCode ^ averageGapSeconds.hashCode;

  @override
  String toString() => 
      'PauseAnalysis(longPausesCount: $longPausesCount, averageGapSeconds: $averageGapSeconds)';
}

/// Comprehensive analysis result from AI processing
@JsonSerializable(explicitToJson: true)
class AnalysisResult {
  final int overallScore;
  final ScoreDetail structure;
  final ScoreDetail clarity;
  final ScoreDetail fluency;
  final FillerWordsAnalysis fillerWords;
  final PauseAnalysis pauses;
  final List<String> suggestions;

  const AnalysisResult({
    required this.overallScore,
    required this.structure,
    required this.clarity,
    required this.fluency,
    required this.fillerWords,
    required this.pauses,
    required this.suggestions,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) =>
      _$AnalysisResultFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisResultToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisResult &&
          runtimeType == other.runtimeType &&
          overallScore == other.overallScore &&
          structure == other.structure &&
          clarity == other.clarity &&
          fluency == other.fluency &&
          fillerWords == other.fillerWords &&
          pauses == other.pauses &&
          suggestions.toString() == other.suggestions.toString();

  @override
  int get hashCode =>
      overallScore.hashCode ^
      structure.hashCode ^
      clarity.hashCode ^
      fluency.hashCode ^
      fillerWords.hashCode ^
      pauses.hashCode ^
      suggestions.hashCode;

  @override
  String toString() => 
      'AnalysisResult(overallScore: $overallScore, structure: $structure, '
      'clarity: $clarity, fluency: $fluency, fillerWords: $fillerWords, '
      'pauses: $pauses, suggestions: $suggestions)';
}