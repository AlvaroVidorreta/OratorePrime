// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScoreDetail _$ScoreDetailFromJson(Map<String, dynamic> json) => ScoreDetail(
      score: (json['score'] as num).toInt(),
      feedback: json['feedback'] as String,
    );

Map<String, dynamic> _$ScoreDetailToJson(ScoreDetail instance) =>
    <String, dynamic>{
      'score': instance.score,
      'feedback': instance.feedback,
    };

FillerWordsAnalysis _$FillerWordsAnalysisFromJson(Map<String, dynamic> json) =>
    FillerWordsAnalysis(
      count: (json['count'] as num).toInt(),
      examples:
          (json['examples'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$FillerWordsAnalysisToJson(
        FillerWordsAnalysis instance) =>
    <String, dynamic>{
      'count': instance.count,
      'examples': instance.examples,
    };

PauseAnalysis _$PauseAnalysisFromJson(Map<String, dynamic> json) =>
    PauseAnalysis(
      longPausesCount: (json['longPausesCount'] as num).toInt(),
      averageGapSeconds: (json['averageGapSeconds'] as num).toDouble(),
    );

Map<String, dynamic> _$PauseAnalysisToJson(PauseAnalysis instance) =>
    <String, dynamic>{
      'longPausesCount': instance.longPausesCount,
      'averageGapSeconds': instance.averageGapSeconds,
    };

AnalysisResult _$AnalysisResultFromJson(Map<String, dynamic> json) =>
    AnalysisResult(
      overallScore: (json['overallScore'] as num).toInt(),
      structure:
          ScoreDetail.fromJson(json['structure'] as Map<String, dynamic>),
      clarity: ScoreDetail.fromJson(json['clarity'] as Map<String, dynamic>),
      fluency: ScoreDetail.fromJson(json['fluency'] as Map<String, dynamic>),
      fillerWords: FillerWordsAnalysis.fromJson(
          json['fillerWords'] as Map<String, dynamic>),
      pauses: PauseAnalysis.fromJson(json['pauses'] as Map<String, dynamic>),
      suggestions: (json['suggestions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AnalysisResultToJson(AnalysisResult instance) =>
    <String, dynamic>{
      'overallScore': instance.overallScore,
      'structure': instance.structure.toJson(),
      'clarity': instance.clarity.toJson(),
      'fluency': instance.fluency.toJson(),
      'fillerWords': instance.fillerWords.toJson(),
      'pauses': instance.pauses.toJson(),
      'suggestions': instance.suggestions,
    };
