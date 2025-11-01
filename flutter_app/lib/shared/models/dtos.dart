import 'package:json_annotation/json_annotation.dart';
import 'enums.dart';
import 'analysis_result.dart';

part 'dtos.g.dart';

/// DTO for creating a new practice session request
@JsonSerializable()
class CreatePracticeSessionDto {
  @JsonKey(fromJson: _practiceModeFromJson, toJson: _practiceModeToJson)
  final PracticeMode mode;
  @JsonKey(fromJson: _sessionDurationFromJson, toJson: _sessionDurationToJson)
  final SessionDuration duration;
  @JsonKey(fromJson: _difficultyLevelFromJson, toJson: _difficultyLevelToJson)
  final DifficultyLevel difficulty;
  final String? topic;
  final String audioData;

  const CreatePracticeSessionDto({
    required this.mode,
    required this.duration,
    required this.difficulty,
    this.topic,
    required this.audioData,
  });

  factory CreatePracticeSessionDto.fromJson(Map<String, dynamic> json) =>
      _$CreatePracticeSessionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatePracticeSessionDtoToJson(this);

  /// Validates the DTO data
  bool isValid() {
    if (audioData.isEmpty) return false;
    if (mode == PracticeMode.free && (topic == null || topic!.trim().isEmpty)) {
      return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePracticeSessionDto &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          duration == other.duration &&
          difficulty == other.difficulty &&
          topic == other.topic &&
          audioData == other.audioData;

  @override
  int get hashCode =>
      mode.hashCode ^
      duration.hashCode ^
      difficulty.hashCode ^
      topic.hashCode ^
      audioData.hashCode;

  @override
  String toString() =>
      'CreatePracticeSessionDto(mode: $mode, duration: $duration, '
      'difficulty: $difficulty, topic: $topic)';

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

/// DTO for AI analysis request to Gemini API
@JsonSerializable()
class AnalysisRequestDto {
  final String audioData;
  final String mode;
  final String difficulty;
  final String? topic;
  final String duration;

  const AnalysisRequestDto({
    required this.audioData,
    required this.mode,
    required this.difficulty,
    this.topic,
    required this.duration,
  });

  factory AnalysisRequestDto.fromJson(Map<String, dynamic> json) =>
      _$AnalysisRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisRequestDtoToJson(this);

  /// Creates an AnalysisRequestDto from a CreatePracticeSessionDto
  factory AnalysisRequestDto.fromCreateSessionDto(CreatePracticeSessionDto dto) {
    return AnalysisRequestDto(
      audioData: dto.audioData,
      mode: dto.mode.value,
      difficulty: dto.difficulty.value,
      topic: dto.topic,
      duration: dto.duration.value,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisRequestDto &&
          runtimeType == other.runtimeType &&
          audioData == other.audioData &&
          mode == other.mode &&
          difficulty == other.difficulty &&
          topic == other.topic &&
          duration == other.duration;

  @override
  int get hashCode =>
      audioData.hashCode ^
      mode.hashCode ^
      difficulty.hashCode ^
      topic.hashCode ^
      duration.hashCode;

  @override
  String toString() =>
      'AnalysisRequestDto(mode: $mode, difficulty: $difficulty, '
      'topic: $topic, duration: $duration)';
}

/// DTO for AI analysis response from Gemini API
@JsonSerializable()
class AnalysisResponseDto {
  final String id;
  final String transcript;
  final Map<String, dynamic> feedback;

  const AnalysisResponseDto({
    required this.id,
    required this.transcript,
    required this.feedback,
  });

  factory AnalysisResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AnalysisResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisResponseDtoToJson(this);

  /// Converts the DTO to an AnalysisResult entity
  AnalysisResult toAnalysisResult() {
    try {
      return AnalysisResult.fromJson(feedback);
    } catch (e) {
      throw FormatException('Invalid feedback format in AnalysisResponseDto: $e');
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalysisResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          transcript == other.transcript &&
          feedback.toString() == other.feedback.toString();

  @override
  int get hashCode => id.hashCode ^ transcript.hashCode ^ feedback.hashCode;

  @override
  String toString() =>
      'AnalysisResponseDto(id: $id, transcript: $transcript)';
}

/// DTO for session summary used in lists and history
@JsonSerializable()
class SessionSummaryDto {
  final String id;
  final String mode;
  final String duration;
  final String difficulty;
  final String? topic;
  final int? overallScore;
  final DateTime createdAt;

  const SessionSummaryDto({
    required this.id,
    required this.mode,
    required this.duration,
    required this.difficulty,
    this.topic,
    this.overallScore,
    required this.createdAt,
  });

  factory SessionSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$SessionSummaryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SessionSummaryDtoToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionSummaryDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          mode == other.mode &&
          duration == other.duration &&
          difficulty == other.difficulty &&
          topic == other.topic &&
          overallScore == other.overallScore &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      mode.hashCode ^
      duration.hashCode ^
      difficulty.hashCode ^
      topic.hashCode ^
      overallScore.hashCode ^
      createdAt.hashCode;

  @override
  String toString() =>
      'SessionSummaryDto(id: $id, mode: $mode, duration: $duration, '
      'difficulty: $difficulty, score: $overallScore)';
}