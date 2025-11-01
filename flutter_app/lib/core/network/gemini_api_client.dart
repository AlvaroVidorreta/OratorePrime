import 'dart:convert' show jsonDecode;
import 'package:dio/dio.dart';
import 'http_client.dart';
import '../utils/logger.dart';
import '../../shared/models/models.dart';

/// Client for interacting with Google Gemini AI API
class GeminiApiClient {
  static const String _transcriptionModel = 'gemini-2.5-flash';
  static const String _analysisModel = 'gemini-2.5-pro';
  
  final HttpClient _httpClient;
  final String _apiKey;

  GeminiApiClient({
    required String apiKey,
    HttpClient? httpClient,
  }) : _apiKey = apiKey,
       _httpClient = httpClient ?? HttpClient(apiKey: apiKey);

  /// Transcribe audio to Spanish text using Gemini API
  Future<String> transcribeAudio(String audioBase64) async {
    try {
      Logger.info('Starting audio transcription with Gemini API');
      
      // Clean audio data (remove data URL prefix if present)
      final audioData = audioBase64.contains(',') 
          ? audioBase64.split(',')[1] 
          : audioBase64;

      if (audioData.isEmpty) {
        throw const ApiException('Invalid audio data format');
      }

      final requestBody = {
        'contents': [
          {
            'parts': [
              {
                'inline_data': {
                  'mime_type': 'audio/webm',
                  'data': audioData,
                }
              },
              {
                'text': 'Transcribe this audio recording to Spanish text. '
                       'Return only the transcription, without any additional '
                       'commentary or formatting. If no speech is detected, '
                       'return "NO_SPEECH".'
              }
            ]
          }
        ]
      };

      final response = await _httpClient.post<Map<String, dynamic>>(
        '/models/$_transcriptionModel:generateContent',
        data: requestBody,
        queryParameters: {'key': _apiKey},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final transcript = _extractTextFromResponse(response.data!);
      
      if (transcript.trim() == 'NO_SPEECH' || transcript.trim().isEmpty) {
        throw const ApiException('No speech detected in audio');
      }

      Logger.info('Audio transcription completed successfully');
      return transcript;
      
    } catch (e) {
      Logger.error('Transcription failed: $e');
      if (e is NetworkException) {
        rethrow;
      }
      throw ApiException('Failed to transcribe audio: ${e.toString()}');
    }
  }

  /// Analyze rhetoric quality using Gemini API
  Future<AnalysisResult> analyzeRhetoric({
    required String transcript,
    required DifficultyLevel difficulty,
    required PracticeMode mode,
    String? topic,
  }) async {
    try {
      Logger.info('Starting rhetoric analysis with Gemini API');
      
      final systemPrompt = _buildAnalysisPrompt(
        difficulty: difficulty,
        mode: mode,
        topic: topic,
      );

      final requestBody = {
        'contents': [
          {
            'parts': [
              {'text': transcript}
            ]
          }
        ],
        'systemInstruction': {
          'parts': [
            {'text': systemPrompt}
          ]
        },
        'generationConfig': {
          'response_mime_type': 'application/json',
          'response_schema': _getAnalysisResponseSchema(),
        }
      };

      final response = await _httpClient.post<Map<String, dynamic>>(
        '/models/$_analysisModel:generateContent',
        data: requestBody,
        queryParameters: {'key': _apiKey},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final analysisJson = _extractTextFromResponse(response.data!);
      final analysisData = _parseAnalysisResponse(analysisJson);
      
      // Add filler words and pause analysis
      final fillerWords = _detectFillerWords(transcript);
      final pauses = _analyzePauses(transcript);
      
      final result = AnalysisResult(
        overallScore: analysisData['overallScore'] as int,
        structure: ScoreDetail.fromJson(analysisData['structure'] as Map<String, dynamic>),
        clarity: ScoreDetail.fromJson(analysisData['clarity'] as Map<String, dynamic>),
        fluency: ScoreDetail.fromJson(analysisData['fluency'] as Map<String, dynamic>),
        fillerWords: fillerWords,
        pauses: pauses,
        suggestions: List<String>.from(analysisData['suggestions'] as List),
      );

      Logger.info('Rhetoric analysis completed successfully');
      return result;
      
    } catch (e) {
      Logger.error('Rhetoric analysis failed: $e');
      if (e is NetworkException) {
        rethrow;
      }
      throw ApiException('Failed to analyze rhetoric: ${e.toString()}');
    }
  }

  /// Build the system prompt for rhetoric analysis
  String _buildAnalysisPrompt({
    required DifficultyLevel difficulty,
    required PracticeMode mode,
    String? topic,
  }) {
    final difficultyInstructions = {
      DifficultyLevel.relaxed: 'Be encouraging and focus on positive aspects. Provide gentle suggestions.',
      DifficultyLevel.moderate: 'Provide balanced feedback with both strengths and areas for improvement.',
      DifficultyLevel.demanding: 'Be thorough and critical. Provide detailed analysis and specific improvement areas.',
    };

    return '''You are an expert rhetoric and public speaking coach. Analyze the following speech transcript and provide detailed feedback.

Difficulty level: ${difficulty.value}
Instructions: ${difficultyInstructions[difficulty]}
Practice mode: ${mode.value}
${topic != null ? 'Topic: $topic' : ''}

Provide scores (0-100) and feedback for:
1. Structure - How well-organized and logical the arguments are
2. Clarity - How clear and understandable the message is
3. Fluency - How smooth and natural the delivery sounds

Also provide:
- An overall score (weighted average)
- 3-5 specific, actionable suggestions for improvement

Respond in JSON format with the following structure:
{
  "overallScore": number,
  "structure": { "score": number, "feedback": string },
  "clarity": { "score": number, "feedback": string },
  "fluency": { "score": number, "feedback": string },
  "suggestions": string[]
}''';
  }

  /// Get the JSON schema for analysis response validation
  Map<String, dynamic> _getAnalysisResponseSchema() {
    return {
      'type': 'object',
      'properties': {
        'overallScore': {'type': 'number'},
        'structure': {
          'type': 'object',
          'properties': {
            'score': {'type': 'number'},
            'feedback': {'type': 'string'},
          },
          'required': ['score', 'feedback'],
        },
        'clarity': {
          'type': 'object',
          'properties': {
            'score': {'type': 'number'},
            'feedback': {'type': 'string'},
          },
          'required': ['score', 'feedback'],
        },
        'fluency': {
          'type': 'object',
          'properties': {
            'score': {'type': 'number'},
            'feedback': {'type': 'string'},
          },
          'required': ['score', 'feedback'],
        },
        'suggestions': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
      'required': ['overallScore', 'structure', 'clarity', 'fluency', 'suggestions'],
    };
  }

  /// Extract text content from Gemini API response
  String _extractTextFromResponse(Map<String, dynamic> responseData) {
    try {
      final candidates = responseData['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw const ApiException('No response candidates from Gemini API');
      }

      final content = candidates[0]['content'] as Map<String, dynamic>?;
      if (content == null) {
        throw const ApiException('No content in Gemini API response');
      }

      final parts = content['parts'] as List?;
      if (parts == null || parts.isEmpty) {
        throw const ApiException('No parts in Gemini API response content');
      }

      final text = parts[0]['text'] as String?;
      if (text == null || text.isEmpty) {
        throw const ApiException('No text in Gemini API response parts');
      }

      return text;
    } catch (e) {
      Logger.error('Failed to extract text from Gemini response: $e');
      throw ApiException('Invalid response format from Gemini API: ${e.toString()}');
    }
  }

  /// Parse and validate analysis response JSON
  Map<String, dynamic> _parseAnalysisResponse(String jsonString) {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Validate required fields
      final requiredFields = ['overallScore', 'structure', 'clarity', 'fluency', 'suggestions'];
      for (final field in requiredFields) {
        if (!data.containsKey(field)) {
          throw ApiException('Missing required field: $field');
        }
      }

      return data;
    } catch (e) {
      Logger.error('Failed to parse analysis response: $e');
      throw ApiException('Invalid analysis response format: ${e.toString()}');
    }
  }

  /// Detect filler words in the transcript
  FillerWordsAnalysis _detectFillerWords(String transcript) {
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

  /// Analyze pauses and speech rhythm
  PauseAnalysis _analyzePauses(String transcript) {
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

    final longPausesCount = (sentences.length - (words.length / 15).floor()).clamp(0, double.infinity).toInt();
    final averageWordsPerSentence = words.length / sentences.length.clamp(1, double.infinity);
    final estimatedGap = averageWordsPerSentence > 20 ? 0.8 : 0.5;

    return PauseAnalysis(
      longPausesCount: longPausesCount,
      averageGapSeconds: (estimatedGap * 10).round() / 10,
    );
  }

  /// Close the API client and clean up resources
  void close() {
    _httpClient.close();
  }
}