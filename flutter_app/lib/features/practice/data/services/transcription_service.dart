import '../../../../core/network/gemini_api_client.dart';
import '../../../../core/utils/logger.dart';

/// Service for handling audio transcription using Gemini AI
class TranscriptionService {
  final GeminiApiClient _apiClient;

  TranscriptionService({
    required GeminiApiClient apiClient,
  }) : _apiClient = apiClient;

  /// Transcribe audio to Spanish text
  /// 
  /// Handles language detection and Spanish text processing.
  /// Throws [TranscriptionException] for transcription errors and empty speech scenarios.
  Future<String> transcribeAudio(String audioBase64) async {
    try {
      Logger.info('Starting audio transcription');
      
      if (audioBase64.isEmpty) {
        throw const TranscriptionException('Audio data is empty');
      }

      // Validate audio data format
      if (!_isValidAudioData(audioBase64)) {
        throw const TranscriptionException('Invalid audio data format');
      }

      final transcript = await _apiClient.transcribeAudio(audioBase64);
      
      // Process and validate the transcript
      final processedTranscript = _processSpanishText(transcript);
      
      if (processedTranscript.isEmpty) {
        throw const TranscriptionException('No speech detected in audio');
      }

      Logger.info('Audio transcription completed successfully');
      return processedTranscript;
      
    } catch (e) {
      Logger.error('Transcription service error: $e');
      
      if (e is TranscriptionException) {
        rethrow;
      }
      
      // Handle network and API exceptions
      if (e.toString().contains('No speech detected')) {
        throw const TranscriptionException('No speech detected in the audio recording');
      }
      
      if (e.toString().contains('timeout') || e.toString().contains('connection')) {
        throw const TranscriptionException('Network error during transcription. Please check your connection.');
      }
      
      if (e.toString().contains('authentication') || e.toString().contains('401')) {
        throw const TranscriptionException('Authentication failed. Please check your API configuration.');
      }
      
      if (e.toString().contains('rate limit') || e.toString().contains('429')) {
        throw const TranscriptionException('Too many requests. Please try again in a moment.');
      }
      
      throw TranscriptionException('Transcription failed: ${e.toString()}');
    }
  }

  /// Validate audio data format
  bool _isValidAudioData(String audioData) {
    // Check if it's a valid base64 string
    if (audioData.contains(',')) {
      // Data URL format: data:audio/webm;base64,<data>
      final parts = audioData.split(',');
      if (parts.length != 2) return false;
      
      final header = parts[0];
      final data = parts[1];
      
      // Validate header format
      if (!header.startsWith('data:audio/') || !header.contains('base64')) {
        return false;
      }
      
      // Validate base64 data
      return _isValidBase64(data);
    } else {
      // Pure base64 format
      return _isValidBase64(audioData);
    }
  }

  /// Check if string is valid base64
  bool _isValidBase64(String data) {
    if (data.isEmpty) return false;
    
    // Base64 should only contain valid characters
    final base64Pattern = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');
    if (!base64Pattern.hasMatch(data)) return false;
    
    // Length should be multiple of 4
    return data.length % 4 == 0;
  }

  /// Process Spanish text and handle language-specific formatting
  String _processSpanishText(String transcript) {
    if (transcript.trim().isEmpty) {
      return '';
    }

    // Remove common transcription artifacts
    String processed = transcript
        .replaceAll(RegExp(r'\[.*?\]'), '') // Remove bracketed content
        .replaceAll(RegExp(r'\(.*?\)'), '') // Remove parenthetical content
        .replaceAll(RegExp(r'<.*?>'), '')   // Remove HTML-like tags
        .trim();

    // Handle Spanish-specific text processing
    processed = _normalizeSpanishText(processed);
    
    // Remove excessive whitespace
    processed = processed.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    return processed;
  }

  /// Normalize Spanish text formatting
  String _normalizeSpanishText(String text) {
    // Ensure proper capitalization after sentence endings
    text = text.replaceAllMapped(
      RegExp(r'([.!?])\s*([a-z])'),
      (match) => '${match.group(1)} ${match.group(2)!.toUpperCase()}',
    );
    
    // Capitalize first letter if not already
    if (text.isNotEmpty && text[0] != text[0].toUpperCase()) {
      text = text[0].toUpperCase() + text.substring(1);
    }
    
    // Fix common Spanish punctuation issues
    text = text
        .replaceAll(RegExp(r'\s+([,.!?;:])'), r'$1') // Remove space before punctuation
        .replaceAll(RegExp(r'([.!?])\s*([.!?])'), r'$1') // Remove duplicate punctuation
        .replaceAll(RegExp(r'([¿¡])\s+'), r'$1'); // Fix Spanish question/exclamation marks
    
    return text;
  }

  /// Check if the transcript contains meaningful Spanish content
  bool _containsMeaningfulContent(String transcript) {
    if (transcript.trim().length < 3) return false;
    
    // Check for common Spanish words or patterns
    final spanishPatterns = [
      RegExp(r'\b(el|la|los|las|un|una|de|en|y|o|que|es|son|está|están)\b', caseSensitive: false),
      RegExp(r'[áéíóúñü]', caseSensitive: false), // Spanish accented characters
      RegExp(r'\b\w+[aeiou]\b', caseSensitive: false), // Words ending in vowels (common in Spanish)
    ];
    
    return spanishPatterns.any((pattern) => pattern.hasMatch(transcript));
  }

  /// Get supported audio formats for transcription
  List<String> getSupportedFormats() {
    return [
      'audio/webm',
      'audio/wav',
      'audio/mp3',
      'audio/m4a',
      'audio/ogg',
    ];
  }

  /// Check if audio format is supported
  bool isFormatSupported(String mimeType) {
    return getSupportedFormats().contains(mimeType.toLowerCase());
  }

  /// Estimate transcription time based on audio duration
  Duration estimateTranscriptionTime(Duration audioDuration) {
    // Rough estimate: transcription takes about 1/3 of audio duration
    final estimatedSeconds = (audioDuration.inSeconds / 3).ceil();
    return Duration(seconds: estimatedSeconds.clamp(5, 30)); // Min 5s, max 30s
  }
}

/// Exception thrown when transcription fails
class TranscriptionException implements Exception {
  final String message;
  
  const TranscriptionException(this.message);
  
  @override
  String toString() => 'TranscriptionException: $message';
}

/// Result of transcription operation with metadata
class TranscriptionResult {
  final String transcript;
  final Duration processingTime;
  final double confidence;
  final String detectedLanguage;
  
  const TranscriptionResult({
    required this.transcript,
    required this.processingTime,
    this.confidence = 1.0,
    this.detectedLanguage = 'es',
  });
  
  @override
  String toString() => 'TranscriptionResult(transcript: $transcript, '
      'processingTime: $processingTime, confidence: $confidence, '
      'detectedLanguage: $detectedLanguage)';
}