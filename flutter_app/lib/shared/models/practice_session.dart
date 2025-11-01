import 'package:json_annotation/json_annotation.dart';
import 'enums.dart';
import 'analysis_result.dart';

part 'practice_session.g.dart';

/// Core entity representing a practice session with all its data
@JsonSerializable(explicitToJson: true)
class PracticeSession {
  final String id;
  @JsonKey(fromJson: _practiceModeFromJson, toJson: _practiceModeToJson)
  final PracticeMode mode;
  @JsonKey(fromJson: _sessionDurationFromJson, toJson: _sessionDurationToJson)
  final SessionDuration duration;
  @JsonKey(fromJson: _difficultyLevelFromJson, toJson: _difficultyLevelToJson)
  final DifficultyLevel difficulty;
  final String? topic;
  final String? transcript;
  final AnalysisResult? feedback;
  final DateTime createdAt;

  const PracticeSession({
    required this.id,
    required this.mode,
    required this.duration,
    required this.difficulty,
    this.topic,
    this.transcript,
    this.feedback,
    required this.createdAt,
  });

  factory PracticeSession.fromJson(Map<String, dynamic> json) =>
      _$PracticeSessionFromJson(json);

  Map<String, dynamic> toJson() => _$PracticeSessionToJson(this);

  /// Creates a new practice session with updated feedback and transcript
  PracticeSession copyWith({
    String? id,
    PracticeMode? mode,
    SessionDuration? duration,
    DifficultyLevel? difficulty,
    String? topic,
    String? transcript,
    AnalysisResult? feedback,
    DateTime? createdAt,
  }) {
    return PracticeSession(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      duration: duration ?? this.duration,
      difficulty: difficulty ?? this.difficulty,
      topic: topic ?? this.topic,
      transcript: transcript ?? this.transcript,
      feedback: feedback ?? this.feedback,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Checks if the session has been completed (has transcript and feedback)
  bool get isCompleted => transcript != null && feedback != null;

  /// Gets the duration in seconds
  int get durationInSeconds => duration.seconds;

  /// Gets a formatted duration string
  String get formattedDuration => duration.label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PracticeSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          mode == other.mode &&
          duration == other.duration &&
          difficulty == other.difficulty &&
          topic == other.topic &&
          transcript == other.transcript &&
          feedback == other.feedback &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      mode.hashCode ^
      duration.hashCode ^
      difficulty.hashCode ^
      topic.hashCode ^
      transcript.hashCode ^
      feedback.hashCode ^
      createdAt.hashCode;

  @override
  String toString() =>
      'PracticeSession(id: $id, mode: $mode, duration: $duration, '
      'difficulty: $difficulty, topic: $topic, createdAt: $createdAt)';

  // JSON conversion helpers for enums
  static PracticeMode _practiceModeFromJson(String value) =>
      PracticeMode.fromString(value);
  
  static String _practiceModeToJson(PracticeMode mode) => mode.toJson();

  static SessionDuration _sessionDurationFromJson(String value) =>
      SessionDuration.fromString(value);
  
  static String _sessionDurationToJson(SessionDuration duration) => duration.toJson();

  static DifficultyLevel _difficultyLevelFromJson(String value) =>
      DifficultyLevel.fromString(value);
  
  static String _difficultyLevelToJson(DifficultyLevel level) => level.toJson();
}