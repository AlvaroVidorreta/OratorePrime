// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PracticeSession _$PracticeSessionFromJson(Map<String, dynamic> json) =>
    PracticeSession(
      id: json['id'] as String,
      mode: PracticeSession._practiceModeFromJson(json['mode'] as String),
      duration:
          PracticeSession._sessionDurationFromJson(json['duration'] as String),
      difficulty: PracticeSession._difficultyLevelFromJson(
          json['difficulty'] as String),
      topic: json['topic'] as String?,
      transcript: json['transcript'] as String?,
      feedback: json['feedback'] == null
          ? null
          : AnalysisResult.fromJson(json['feedback'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$PracticeSessionToJson(PracticeSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'mode': PracticeSession._practiceModeToJson(instance.mode),
      'duration': PracticeSession._sessionDurationToJson(instance.duration),
      'difficulty': PracticeSession._difficultyLevelToJson(instance.difficulty),
      'topic': instance.topic,
      'transcript': instance.transcript,
      'feedback': instance.feedback?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
