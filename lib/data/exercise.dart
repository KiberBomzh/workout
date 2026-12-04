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

  Exercise({
    this.id = 0,
    required this.name,
    required this.description,
  });
}

@Entity()
class ExerciseLog {
  @Id()
  int id;

  final workoutLog = ToOne<WorkoutLog>();

  @Backlink('exerciseLog')
  final ToMany<SetLog> sets = ToMany<SetLog>();

  final ToOne<Exercise> exercise = ToOne<Exercise>();

  ExerciseLog({
    this.id = 0,
  });

  static ExerciseLog fromExercise(Exercise exercise) {
    final log = ExerciseLog();
    log.exercise.target = exercise;
    return log;
  }
}
