class Exercise {
  final String name;
  final String description;

  const Exercise({
    required this.name,
    required this.description,
  });
}

class ExerciseLog extends Exercise {
  final int reps;
  final Duration rest;

  const ExerciseLog({
    required super.name,
    required super.description,
    required this.reps,
    required this.rest,
  });
}
