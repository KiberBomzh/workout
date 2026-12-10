import 'package:objectbox/objectbox.dart';

import './exercise.dart';


abstract class AbstractWorkout {
  String get name;
  List<AbstractExercise> get exercises;
  String get durationStr;
}

@Entity()
class WorkoutLog implements AbstractWorkout {
  @Id()
  int id;

  @override
  final String name;

  @Index()
  @Property(type: .date)
  final DateTime date;

  final int durationInSeconds;

  @Backlink('workoutLog')
  @override
  final ToMany<ExerciseLog> exercises = ToMany<ExerciseLog>();

  WorkoutLog({
    this.id = 0,
    this.name = "Workout",
    required this.date,
    required this.durationInSeconds,
  });

  static WorkoutLog fromTemplate(WorkoutTemplate template, {
    required Duration duration,
  }) {
    final log = WorkoutLog(
      date: DateTime.now().subtract(duration),
      durationInSeconds: duration.inSeconds,
    );
    for (final exerciseTemplate in template.exercises) {
      log.exercises.add(exerciseTemplate.asLog);
    }

    return log;
  }

  Duration get duration => Duration(seconds: durationInSeconds);
  @Transient()
  @override
  String get durationStr {
    final duration = this.duration.toString();
    final index = duration.indexOf('.');
    return duration.substring(0, index);
  }
}

@Entity()
class WorkoutTemplate implements AbstractWorkout {
  @Id()
  int id;

  @override
  final String name;

  @Backlink('workoutTemplate')
  @override
  final ToMany<ExerciseTemplate> exercises = ToMany<ExerciseTemplate>();

  @Transient()
  @override
  String get durationStr => '';

  WorkoutTemplate({
    this.id = 0,
    this.name = "Workout",
  });
}
