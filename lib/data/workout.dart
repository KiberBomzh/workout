import 'package:objectbox/objectbox.dart';

import './exercise.dart';


@Entity()
class WorkoutLog {
  @Id()
  int id;

  final String name;

  @Index()
  @Property(type: .date)
  final DateTime date;

  final int durationInSeconds;

  @Backlink('workoutLog')
  final ToMany<ExerciseLog> exercises = ToMany<ExerciseLog>();

  WorkoutLog({
    this.id = 0,
    this.name = "Workout",
    required this.date,
    required this.durationInSeconds,
  });
}

