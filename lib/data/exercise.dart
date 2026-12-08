import 'package:objectbox/objectbox.dart';

import './set.dart';
import './workout.dart';


@Entity()
class Exercise {
  @Id()
  int id;

  String name;
  String description;

  final ToOne<Exercise> parent = ToOne<Exercise>();

  @Backlink('parent')
  final ToMany<Exercise> children = ToMany<Exercise>();

  List<int> primaryMuscles;
  List<int> secondaryMuscles;

  Exercise({
    this.id = 0,
    required this.name,
    required this.description,
    required this.primaryMuscles,
    required this.secondaryMuscles,
  });
}

enum Muscle {
  // Arms
  delts(1),
  biceps(2),
  triceps(3),
  forearms(4),

  // Back
  traps(5),
  lats(6),

  // Front
  chest(7),
  obliques(8),
  abs(9),

  // Legs
  glutes(10),
  hamstrings(11),
  quads(12),
  calves(13);

  final int id;
  const Muscle(this.id);

  static Muscle fromId(int id) {
    return values.firstWhere((e) => e.id == id, orElse: () => delts);
  }

  // ignore: non_constant_identifier_names
  String to_string() {
    return switch (this) {
      delts => 'Delts',
      biceps => 'Biceps',
      triceps => 'Triceps',
      forearms => 'Forearms',
      traps => 'Traps',
      lats => 'Lats',
      chest => 'Chest',
      obliques => 'Obliques',
      abs => 'Abs',
      glutes => 'Glutes',
      hamstrings => 'Hamstrings',
      quads => 'Quads',
      calves => 'Calves',
    };
  }
}

@Entity()
class ExerciseLog {
  @Id()
  int id;

  final workoutLog = ToOne<WorkoutLog>();

  @Backlink('exerciseLog')
  final ToMany<SetLog> sets = ToMany<SetLog>();

  final ToOne<Exercise> exercise = ToOne<Exercise>();

  final List<int> measures;

  @Transient()
  Duration? rest;

  ExerciseLog({
    this.id = 0,
    required this.measures,
    this.rest,
  });

  static ExerciseLog fromExercise(Exercise exercise) {
    final log = ExerciseLog(measures: []);
    log.exercise.target = exercise;
    return log;
  }
}

enum Measure {
  reps,
  weight,
  duration,
  distance,
}
