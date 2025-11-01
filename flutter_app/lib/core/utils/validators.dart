/// Validation utilities for form inputs and data validation
class Validators {
  /// Validate if a string is not empty
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  /// Validate topic input for free speech mode
  static String? validateTopic(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a topic for your speech';
    }
    
    if (value.trim().length < 3) {
      return 'Topic must be at least 3 characters long';
    }
    
    if (value.trim().length > 100) {
      return 'Topic must be less than 100 characters';
    }
    
    return null;
  }

  /// Validate duration selection
  static String? validateDuration(int? value) {
    if (value == null) {
      return 'Please select a practice duration';
    }
    
    const validDurations = [3, 5, 10];
    if (!validDurations.contains(value)) {
      return 'Invalid duration selected';
    }
    
    return null;
  }

  /// Validate difficulty level
  static String? validateDifficulty(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a difficulty level';
    }
    
    const validDifficulties = ['relaxed', 'moderate', 'demanding'];
    if (!validDifficulties.contains(value.toLowerCase())) {
      return 'Invalid difficulty level selected';
    }
    
    return null;
  }

  /// Validate practice mode
  static String? validatePracticeMode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a practice mode';
    }
    
    const validModes = ['free', 'random', 'bullet', 'debate', 'explanation'];
    if (!validModes.contains(value.toLowerCase())) {
      return 'Invalid practice mode selected';
    }
    
    return null;
  }

  /// Validate session ID format
  static String? validateSessionId(String? value) {
    if (value == null || value.isEmpty) {
      return 'Session ID is required';
    }
    
    // Basic UUID format validation
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    );
    
    if (!uuidRegex.hasMatch(value)) {
      return 'Invalid session ID format';
    }
    
    return null;
  }

  /// Validate audio file base64 data
  static String? validateAudioData(String? value) {
    if (value == null || value.isEmpty) {
      return 'Audio data is required';
    }
    
    if (value.length < 100) {
      return 'Audio data appears to be too short';
    }
    
    // Basic base64 validation
    try {
      final bytes = value.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      if (bytes.length % 4 != 0) {
        return 'Invalid audio data format';
      }
    } catch (e) {
      return 'Invalid audio data format';
    }
    
    return null;
  }
}