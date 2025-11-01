// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatePracticeSessionDto _$CreatePracticeSessionDtoFromJson(
        Map<String, dynamic> json) =>
    CreatePracticeSessionDto(
      mode: CreatePracticeSessionDto._practiceModeFromJson(
          json['mode'] as String),
      duration: CreatePracticeSessionDto._sessionDurationFromJson(
          json['duration'] as String),
      difficulty: CreatePracticeSessionDto._difficultyLevelFromJson(
          json['difficulty'] as String),
      topic: json['topic'] as String?,
      audioData: json['audioData'] as String,
    );

Map<String, dynamic> _$CreatePracticeSessionDtoToJson(
        CreatePracticeSessionDto instance) =>
    <String, dynamic>{
      'mode': CreatePracticeSessionDto._practiceModeToJson(instance.mode),
      'duration':
          CreatePracticeSessionDto._sessionDurationToJson(instance.duration),
      'difficulty':
          CreatePracticeSessionDto._difficultyLevelToJson(instance.difficulty),
      'topic': instance.topic,
      'audioData': instance.audioData,
    };

AnalysisRequestDto _$AnalysisRequestDtoFromJson(Map<String, dynamic> json) =>
    AnalysisRequestDto(
      audioData: json['audioData'] as String,
      mode: json['mode'] as String,
      difficulty: json['difficulty'] as String,
      topic: json['topic'] as String?,
      duration: json['duration'] as String,
    );

Map<String, dynamic> _$AnalysisRequestDtoToJson(AnalysisRequestDto instance) =>
    <String, dynamic>{
      'audioData': instance.audioData,
      'mode': instance.mode,
      'difficulty': instance.difficulty,
      'topic': instance.topic,
      'duration': instance.duration,
    };

AnalysisResponseDto _$AnalysisResponseDtoFromJson(Map<String, dynamic> json) =>
    AnalysisResponseDto(
      id: json['id'] as String,
      transcript: json['transcript'] as String,
      feedback: json['feedback'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$AnalysisResponseDtoToJson(
        AnalysisResponseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transcript': instance.transcript,
      'feedback': instance.feedback,
    };

SessionSummaryDto _$SessionSummaryDtoFromJson(Map<String, dynamic> json) =>
    SessionSummaryDto(
      id: json['id'] as String,
      mode: json['mode'] as String,
      duration: json['duration'] as String,
      difficulty: json['difficulty'] as String,
      topic: json['topic'] as String?,
      overallScore: (json['overallScore'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$SessionSummaryDtoToJson(SessionSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'mode': instance.mode,
      'duration': instance.duration,
      'difficulty': instance.difficulty,
      'topic': instance.topic,
      'overallScore': instance.overallScore,
      'createdAt': instance.createdAt.toIso8601String(),
    };
