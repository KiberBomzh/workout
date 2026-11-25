import 'package:objectbox/objectbox.dart';

import './set.dart';
import './workout.dart';


@Entity()
class Exercise {
  @Id()
  int id;

  final String name;
  final String description;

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

  final exercise = ToOne<Exercise>();

  ExerciseLog({
    this.id = 0,
  });

  static ExerciseLog fromExercise(Exercise exercise) {
    final log = ExerciseLog();
    log.exercise.target = exercise;
    return log;
  }
}
