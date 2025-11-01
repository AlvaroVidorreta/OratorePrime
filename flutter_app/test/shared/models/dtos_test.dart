import 'package:flutter_test/flutter_test.dart';
import 'package:oratore/shared/models/models.dart';

void main() {
  group('CreatePracticeSessionDto', () {
    test('should create instance with required fields', () {
      final dto = CreatePracticeSessionDto(
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: 'Test topic',
        audioData: 'base64audiodata',
      );
      
      expect(dto.mode, PracticeMode.free);
      expect(dto.duration, SessionDuration.medium);
      expect(dto.difficulty, DifficultyLevel.moderate);
      expect(dto.topic, 'Test topic');
      expect(dto.audioData, 'base64audiodata');
    });

    test('should serialize to and from JSON correctly', () {
      final original = CreatePracticeSessionDto(
        mode: PracticeMode.bullet,
        duration: SessionDuration.short,
        difficulty: DifficultyLevel.demanding,
        audioData: 'testdata123',
      );
      
      final json = original.toJson();
      final restored = CreatePracticeSessionDto.fromJson(json);
      
      expect(restored, original);
      expect(json['mode'], 'bullet');
      expect(json['duration'], '3');
      expect(json['difficulty'], 'demanding');
    });

    test('should validate correctly', () {
      final validDto = CreatePracticeSessionDto(
        mode: PracticeMode.random,
        duration: SessionDuration.long,
        difficulty: DifficultyLevel.relaxed,
        audioData: 'validaudiodata',
      );
      expect(validDto.isValid(), true);
      
      final invalidDto = CreatePracticeSessionDto(
        mode: PracticeMode.free,
        duration: SessionDuration.medium,
        difficulty: DifficultyLevel.moderate,
        topic: null, // Required for free mode
        audioData: 'data',
      );
      expect(invalidDto.isValid(), false);
      
      final emptyAudioDto = CreatePracticeSessionDto(
        mode: PracticeMode.random,
        duration: SessionDuration.short,
        difficulty: DifficultyLevel.relaxed,
        audioData: '', // Empty audio data
      );
      expect(emptyAudioDto.isValid(), false);
    });
  });

  group('AnalysisRequestDto', () {
    test('should create instance with all fields', () {
      const dto = AnalysisRequestDto(
        audioData: 'base64data',
        mode: 'free',
        difficulty: 'moderate',
        topic: 'Test topic',
        duration: '5',
      );
      
      expect(dto.audioData, 'base64data');
      expect(dto.mode, 'free');
      expect(dto.difficulty, 'moderate');
      expect(dto.topic, 'Test topic');
      expect(dto.duration, '5');
    });

    test('should create from CreatePracticeSessionDto', () {
      final createDto = CreatePracticeSessionDto(
        mode: PracticeMode.debate,
        duration: SessionDuration.long,
        difficulty: DifficultyLevel.demanding,
        topic: 'Politics',
        audioData: 'audiodata123',
      );
      
      final analysisDto = AnalysisRequestDto.fromCreateSessionDto(createDto);
      
      expect(analysisDto.mode, 'debate');
      expect(analysisDto.duration, '10');
      expect(analysisDto.difficulty, 'demanding');
      expect(analysisDto.topic, 'Politics');
      expect(analysisDto.audioData, 'audiodata123');
    });

    test('should serialize to and from JSON correctly', () {
      const original = AnalysisRequestDto(
        audioData: 'testdata',
        mode: 'explanation',
        difficulty: 'relaxed',
        duration: '3',
      );
      
      final json = original.toJson();
      final restored = AnalysisRequestDto.fromJson(json);
      
      expect(restored, original);
    });
  });

  group('AnalysisResponseDto', () {
    test('should create instance with feedback', () {
      final feedbackMap = {
        'overallScore': 85,
        'structure': {'score': 80, 'feedback': 'Good'},
        'clarity': {'score': 90, 'feedback': 'Clear'},
        'fluency': {'score': 85, 'feedback': 'Smooth'},
        'fillerWords': {'count': 2, 'examples': ['um']},
        'pauses': {'longPausesCount': 1, 'averageGapSeconds': 1.0},
        'suggestions': ['Great job!'],
      };
      
      final dto = AnalysisResponseDto(
        id: 'response-123',
        transcript: 'Test transcript',
        feedback: feedbackMap,
      );
      
      expect(dto.id, 'response-123');
      expect(dto.transcript, 'Test transcript');
      expect(dto.feedback['overallScore'], 85);
    });

    test('should convert to AnalysisResult', () {
      final feedbackMap = {
        'overallScore': 75,
        'structure': {'score': 70, 'feedback': 'Needs work'},
        'clarity': {'score': 80, 'feedback': 'Clear enough'},
        'fluency': {'score': 75, 'feedback': 'Good pace'},
        'fillerWords': {'count': 5, 'examples': ['eh', 'um']},
        'pauses': {'longPausesCount': 3, 'averageGapSeconds': 2.0},
        'suggestions': ['Practice more'],
      };
      
      final dto = AnalysisResponseDto(
        id: 'test-id',
        transcript: 'Test',
        feedback: feedbackMap,
      );
      
      final result = dto.toAnalysisResult();
      expect(result.overallScore, 75);
      expect(result.structure.score, 70);
      expect(result.clarity.feedback, 'Clear enough');
      expect(result.fillerWords.count, 5);
    });

    test('should throw FormatException for invalid feedback', () {
      final dto = AnalysisResponseDto(
        id: 'test-id',
        transcript: 'Test',
        feedback: {'invalid': 'data'},
      );
      
      expect(() => dto.toAnalysisResult(), throwsFormatException);
    });
  });

  group('SessionSummaryDto', () {
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2024, 1, 15, 14, 30);
    });

    test('should create instance with all fields', () {
      final dto = SessionSummaryDto(
        id: 'summary-123',
        mode: 'free',
        duration: '5',
        difficulty: 'moderate',
        topic: 'Test topic',
        overallScore: 88,
        createdAt: testDate,
      );
      
      expect(dto.id, 'summary-123');
      expect(dto.mode, 'free');
      expect(dto.duration, '5');
      expect(dto.difficulty, 'moderate');
      expect(dto.topic, 'Test topic');
      expect(dto.overallScore, 88);
      expect(dto.createdAt, testDate);
    });

    test('should serialize to and from JSON correctly', () {
      final original = SessionSummaryDto(
        id: 'test-id',
        mode: 'random',
        duration: '3',
        difficulty: 'relaxed',
        overallScore: 92,
        createdAt: testDate,
      );
      
      final json = original.toJson();
      final restored = SessionSummaryDto.fromJson(json);
      
      expect(restored, original);
      expect(json['mode'], 'random');
      expect(json['overallScore'], 92);
    });

    test('should handle optional fields', () {
      final dto = SessionSummaryDto(
        id: 'minimal-id',
        mode: 'bullet',
        duration: '10',
        difficulty: 'demanding',
        createdAt: testDate,
      );
      
      expect(dto.topic, null);
      expect(dto.overallScore, null);
      
      final json = dto.toJson();
      final restored = SessionSummaryDto.fromJson(json);
      expect(restored, dto);
    });
  });
}