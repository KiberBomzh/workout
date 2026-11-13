import 'package:objectbox/objectbox.dart';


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
  final int reps;
  final Duration rest;

  ExerciseLog({
    required super.name,
    required super.description,
    required this.reps,
    required this.rest,
  });
}
