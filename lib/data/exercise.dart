import 'package:objectbox/objectbox.dart';

import './set.dart';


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

class ExerciseLog extends Exercise {
  final List<SetLog> sets;

  ExerciseLog({
    required super.name,
    required super.description,
    required this.sets,
  });

  static ExerciseLog fromExercise(Exercise exercise) => ExerciseLog(
    name: exercise.name,
    description: exercise.description,
    sets: [],
  );
}
