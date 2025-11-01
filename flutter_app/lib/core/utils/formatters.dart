import 'package:intl/intl.dart';

/// Formatting utilities for displaying data in the UI
class Formatters {
  /// Format duration in minutes to human-readable string
  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '${minutes}m';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '${hours}h';
      } else {
        return '${hours}h ${remainingMinutes}m';
      }
    }
  }

  /// Format practice mode for display
  static String formatPracticeMode(String mode) {
    switch (mode.toLowerCase()) {
      case 'free':
        return 'Free Speech';
      case 'random':
        return 'Random Topics';
      case 'bullet':
        return 'Bullet Questions';
      case 'debate':
        return 'Debates';
      case 'explanation':
        return 'Explanations';
      default:
        return mode.toUpperCase();
    }
  }

  /// Format difficulty level for display
  static String formatDifficulty(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'relaxed':
        return 'Relaxed';
      case 'moderate':
        return 'Moderate';
      case 'demanding':
        return 'Demanding';
      default:
        return difficulty.toUpperCase();
    }
  }

  /// Format score as percentage
  static String formatScore(int score) {
    return '$score%';
  }

  /// Format date for session history
  static String formatSessionDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today ${DateFormat.Hm().format(date)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${DateFormat.Hm().format(date)}';
    } else if (difference.inDays < 7) {
      return DateFormat.E().add_Hm().format(date);
    } else {
      return DateFormat.MMMd().add_Hm().format(date);
    }
  }

  /// Format relative time (e.g., "2 hours ago")
  static String formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;
      return '${weeks}w ago';
    } else {
      final months = difference.inDays ~/ 30;
      return '${months}mo ago';
    }
  }

  /// Format relative date for session history tiles
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hoy';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;
      return '${weeks}sem';
    } else {
      return DateFormat.MMMd('es').format(date);
    }
  }

  /// Format file size in bytes to human-readable string
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// Format recording time (mm:ss)
  static String formatRecordingTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Format transcript with highlighting
  static String formatTranscript(String transcript, {int? maxLength}) {
    if (transcript.isEmpty) return 'No transcript available';
    
    String formatted = transcript.trim();
    
    if (maxLength != null && formatted.length > maxLength) {
      formatted = '${formatted.substring(0, maxLength)}...';
    }
    
    return formatted;
  }

  /// Format feedback suggestions as bullet points
  static String formatSuggestions(List<String> suggestions) {
    if (suggestions.isEmpty) return 'No suggestions available';
    
    return suggestions
        .map((suggestion) => '• $suggestion')
        .join('\n');
  }
}