/// Validation utilities for data models and DTOs
class ValidationUtils {
  /// Validates audio data format (base64)
  static bool isValidAudioData(String audioData) {
    if (audioData.isEmpty) return false;
    
    // Basic base64 validation
    final base64Pattern = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');
    return base64Pattern.hasMatch(audioData) && audioData.length > 100;
  }

  /// Validates topic string for free speech mode
  static bool isValidTopic(String? topic) {
    if (topic == null) return false;
    final trimmed = topic.trim();
    return trimmed.isNotEmpty && trimmed.length >= 3 && trimmed.length <= 200;
  }

  /// Validates session ID format
  static bool isValidSessionId(String id) {
    if (id.isEmpty) return false;
    // UUID v4 pattern
    final uuidPattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      caseSensitive: false,
    );
    return uuidPattern.hasMatch(id);
  }

  /// Validates score range (0-100)
  static bool isValidScore(int score) {
    return score >= 0 && score <= 100;
  }

  /// Validates transcript content
  static bool isValidTranscript(String? transcript) {
    if (transcript == null) return false;
    final trimmed = transcript.trim();
    return trimmed.isNotEmpty && trimmed.length >= 10;
  }

  /// Validates feedback suggestions list
  static bool isValidSuggestions(List<String>? suggestions) {
    if (suggestions == null) return false;
    if (suggestions.isEmpty) return true; // Empty list is valid
    
    return suggestions.every((suggestion) => 
        suggestion.trim().isNotEmpty && suggestion.length <= 500);
  }

  /// Validates filler words examples
  static bool isValidFillerWordsExamples(List<String>? examples) {
    if (examples == null) return false;
    if (examples.isEmpty) return true; // Empty list is valid
    
    return examples.every((example) => 
        example.trim().isNotEmpty && example.length <= 50);
  }

  /// Validates pause analysis values
  static bool isValidPauseAnalysis(int longPausesCount, double averageGapSeconds) {
    return longPausesCount >= 0 && 
           averageGapSeconds >= 0.0 && 
           averageGapSeconds <= 60.0; // Max 60 seconds average gap
  }
}

/// Custom exceptions for validation errors
class ValidationException implements Exception {
  final String message;
  final String field;

  const ValidationException(this.message, this.field);

  @override
  String toString() => 'ValidationException: $message (field: $field)';
}

/// Validation result class
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  const ValidationResult({
    required this.isValid,
    this.errors = const [],
  });

  factory ValidationResult.valid() => const ValidationResult(isValid: true);
  
  factory ValidationResult.invalid(List<String> errors) => 
      ValidationResult(isValid: false, errors: errors);

  factory ValidationResult.singleError(String error) => 
      ValidationResult(isValid: false, errors: [error]);

  @override
  String toString() => isValid 
      ? 'ValidationResult: Valid' 
      : 'ValidationResult: Invalid - ${errors.join(', ')}';
}