import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/models/enums.dart';
import '../../../home/presentation/providers/home_providers.dart';

part 'practice_setup_providers.g.dart';

/// Provider for selected duration
final selectedDurationProvider = StateProvider<SessionDuration?>((ref) => null);

/// Provider for selected difficulty level
final selectedDifficultyProvider = StateProvider<DifficultyLevel?>((ref) => null);

/// Provider for topic text controller
final topicControllerProvider = StateProvider<TextEditingController>((ref) {
  final controller = TextEditingController();
  
  // Clean up when provider is disposed
  ref.onDispose(() {
    controller.dispose();
  });
  
  return controller;
});

/// Provider that validates if the form is ready to start practice
@riverpod
bool isFormValid(IsFormValidRef ref) {
  final selectedMode = ref.watch(selectedPracticeModeProvider);
  final selectedDuration = ref.watch(selectedDurationProvider);
  final selectedDifficulty = ref.watch(selectedDifficultyProvider);
  final topicController = ref.watch(topicControllerProvider);
  
  // Basic validation: mode, duration, and difficulty must be selected
  if (selectedMode == null || selectedDuration == null || selectedDifficulty == null) {
    return false;
  }
  
  // If mode requires topic, topic must be provided
  if (selectedMode.requiresTopic) {
    final topic = topicController.text.trim();
    if (topic.isEmpty) {
      return false;
    }
  }
  
  return true;
}

/// Provider for practice configuration
@riverpod
PracticeConfiguration? practiceConfiguration(PracticeConfigurationRef ref) {
  final selectedMode = ref.watch(selectedPracticeModeProvider);
  final selectedDuration = ref.watch(selectedDurationProvider);
  final selectedDifficulty = ref.watch(selectedDifficultyProvider);
  final topicController = ref.watch(topicControllerProvider);
  
  if (selectedMode == null || selectedDuration == null || selectedDifficulty == null) {
    return null;
  }
  
  final topic = topicController.text.trim();
  
  return PracticeConfiguration(
    mode: selectedMode,
    duration: selectedDuration,
    difficulty: selectedDifficulty,
    topic: topic.isNotEmpty ? topic : null,
  );
}

/// Configuration for a practice session
class PracticeConfiguration {
  final PracticeMode mode;
  final SessionDuration duration;
  final DifficultyLevel difficulty;
  final String? topic;

  const PracticeConfiguration({
    required this.mode,
    required this.duration,
    required this.difficulty,
    this.topic,
  });

  @override
  String toString() {
    return 'PracticeConfiguration(mode: $mode, duration: $duration, difficulty: $difficulty, topic: $topic)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PracticeConfiguration &&
          runtimeType == other.runtimeType &&
          mode == other.mode &&
          duration == other.duration &&
          difficulty == other.difficulty &&
          topic == other.topic;

  @override
  int get hashCode =>
      mode.hashCode ^
      duration.hashCode ^
      difficulty.hashCode ^
      topic.hashCode;
}