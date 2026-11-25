import 'package:objectbox/objectbox.dart';

import './exercise.dart';


@Entity()
class SetLog {
  @Id()
  int id;

  final ToOne<ExerciseLog> exerciseLog = ToOne<ExerciseLog>();

  final int reps;

  SetLog({
    this.id = 0,
    required this.reps,
  });
}
