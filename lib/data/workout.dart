import 'package:objectbox/objectbox.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workout/utils/services/store.dart';

import './exercise.dart';


abstract class AbstractWorkout {
  int get id;
  String get name;
  List<AbstractExercise> get exercises;
  String get durationStr;
  DateTime? get date;
  Color get color;

  WorkoutLog get asLog;
  WorkoutTemplate get asTemplate;

  bool get isLog;
  bool get isTemplate;

  void removeFromDb();
}

const defaultWorkoutName = "Workout";
const defaultWorkoutColor = 0xFF9E9E9E;

@Entity()
class WorkoutLog implements AbstractWorkout {
  @Id()
  @override
  int id;

  @override
  final String name;

  final int colorAsInt;
  
  @Transient()
  @override
  Color get color => Color(colorAsInt);

  @Index()
  @Property(type: .date)
  @override
  final DateTime date;

  final int durationInSeconds;

  @Backlink('workoutLog')
  @override
  final ToMany<ExerciseLog> exercises = ToMany<ExerciseLog>();

  WorkoutLog({
    this.id = 0,
    this.name = defaultWorkoutName,
    this.colorAsInt = defaultWorkoutColor,
    required this.date,
    required this.durationInSeconds,
  });

  static WorkoutLog fromTemplate(WorkoutTemplate template, {
    required Duration duration,
  }) {
    final log = WorkoutLog(
      name: template.name,
      date: DateTime.now().subtract(duration),
      durationInSeconds: duration.inSeconds,
    );
    for (final exerciseTemplate in template.exercises) {
      log.exercises.add(exerciseTemplate.asLog);
    }

    return log;
  }

  @Transient()
  @override
  WorkoutLog get asLog => this;

  @Transient()
  @override
  WorkoutTemplate get asTemplate => WorkoutTemplate.fromLog(this);

  @Transient()
  @override
  bool get isLog => true;

  @Transient()
  @override
  bool get isTemplate => false;

  Duration get duration => Duration(seconds: durationInSeconds);
  @Transient()
  @override
  String get durationStr {
    final duration = this.duration.toString();
    final index = duration.indexOf('.');
    return duration.substring(0, index);
  }

  @override
  void removeFromDb() {
    for (final e in exercises) {
      e.removeFromDb();
    }
    if (id == 0) return;
    Boxes.workoutLogs.remove(id);
  }
}

@Entity()
class WorkoutTemplate implements AbstractWorkout {
  @Id()
  @override
  int id;

  @override
  String name;

  @Transient()
  @override
  Color color;

  int get dbColor => color.toARGB32();
  set dbColor(int value) => color = Color(value);

  @Backlink('workoutTemplate')
  @override
  final ToMany<ExerciseTemplate> exercises = ToMany<ExerciseTemplate>();

  @Transient()
  @override
  String get durationStr => '';

  @Transient()
  @override
  DateTime? get date => null;

  @Backlink('template')
  final ToMany<PlannedWorkout> planned = ToMany<PlannedWorkout>();

  WorkoutTemplate({
    this.id = 0,
    this.name = defaultWorkoutName,
    this.color = const Color(defaultWorkoutColor),
  });

  static WorkoutTemplate fromLog(WorkoutLog log) {
    final template = WorkoutTemplate(name: log.name);
    for (final exerciseLog in log.exercises) {
      template.exercises.add(exerciseLog.asTemplate);
    }

    return template;
  }

  @Transient()
  @override
  WorkoutTemplate get asTemplate => this;

  @Transient()
  @override
  WorkoutLog get asLog => WorkoutLog.fromTemplate(this, duration: Duration());

  @Transient()
  @override
  bool get isTemplate => true;

  @Transient()
  @override
  bool get isLog => false;

  @override
  void removeFromDb() {
    for (final e in exercises) {
      e.removeFromDb();
    }
    for (final p in planned) {
      if (p.id == 0) continue;
      Boxes.plannedWorkouts.remove(p.id);
    }
    if (id == 0) return;
    Boxes.workoutTemplates.remove(id);
  }
}

@Entity()
class PlannedWorkout {
  @Id()
  int id;

  @Index()
  @Property(type: .date)
  DateTime date;

  final ToOne<WorkoutTemplate> template = ToOne<WorkoutTemplate>();

  PlannedWorkout({
    this.id = 0,
    required this.date,
  });
}
