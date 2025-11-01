/// Enumeration for different practice modes available in the app
enum PracticeMode {
  free('free', 'Práctica Libre', 'Habla sobre cualquier tema que elijas', true),
  random('random', 'Tema Random', 'Te asignamos un tema sorpresa', false),
  bullet('bullet', 'Bullet Questions', 'Responde preguntas puntuales', false),
  debate('debate', 'Debate', 'Defiende una postura argumentada', false),
  explanation('explanation', 'Explicación', 'Explica un concepto complejo', false);

  const PracticeMode(this.value, this.title, this.description, this.requiresTopic);

  final String value;
  final String title;
  final String description;
  final bool requiresTopic;

  static PracticeMode fromString(String value) {
    return PracticeMode.values.firstWhere(
      (mode) => mode.value == value,
      orElse: () => throw ArgumentError('Invalid practice mode: $value'),
    );
  }

  String toJson() => value;
}

/// Enumeration for difficulty levels that adjust feedback tone and detail
enum DifficultyLevel {
  relaxed('relaxed', 'Relajado', 'Feedback general y positivo'),
  moderate('moderate', 'Moderado', 'Análisis equilibrado con sugerencias'),
  demanding('demanding', 'Exigente', 'Análisis detallado y crítico');

  const DifficultyLevel(this.value, this.label, this.description);

  final String value;
  final String label;
  final String description;

  static DifficultyLevel fromString(String value) {
    return DifficultyLevel.values.firstWhere(
      (level) => level.value == value,
      orElse: () => throw ArgumentError('Invalid difficulty level: $value'),
    );
  }

  String toJson() => value;
}

/// Enumeration for practice session durations
enum SessionDuration {
  short('3', '3 min', 180),
  medium('5', '5 min', 300),
  long('10', '10 min', 600);

  const SessionDuration(this.value, this.label, this.seconds);

  final String value;
  final String label;
  final int seconds;

  static SessionDuration fromString(String value) {
    return SessionDuration.values.firstWhere(
      (duration) => duration.value == value,
      orElse: () => throw ArgumentError('Invalid duration: $value'),
    );
  }

  String toJson() => value;
}