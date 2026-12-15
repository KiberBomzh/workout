import 'package:objectbox/objectbox.dart';
import 'package:workout/utils/services/store.dart';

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


  @Backlink('exerciseRelation')
  final ToMany<ExerciseLog> usedInLogs = ToMany<ExerciseLog>();

  @Backlink('exerciseRelation')
  final ToMany<ExerciseTemplate> usedInTemplates = ToMany<ExerciseTemplate>();

  @Transient()
  bool get isUsed => usedInLogs.isNotEmpty || usedInTemplates.isNotEmpty;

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

abstract class AbstractExercise {
  int get id;
  Exercise? get exercise;
  List<AbstractSet> get sets;
  List<int> get measures;
  Duration? get rest;

  AbstractWorkout? get backlink;

  ExerciseLog get asLog;
  ExerciseTemplate get asTemplate;

  void removeFromDb();
}

@Entity()
class ExerciseLog implements AbstractExercise {
  @Id()
  @override
  int id;

  final workoutLog = ToOne<WorkoutLog>();

  @Transient()
  @override
  AbstractWorkout? get backlink => workoutLog.target;


  @Backlink('exerciseLog')
  @override
  final ToMany<SetLog> sets = ToMany<SetLog>();

  final ToOne<Exercise> exerciseRelation = ToOne<Exercise>();

  @Transient()
  @override
  Exercise? get exercise => exerciseRelation.target;
  set exercise(Exercise? value) => exerciseRelation.target = value;

  @override
  final List<int> measures;

  @Transient()
  @override
  Duration? get rest => null;

  ExerciseLog({
    this.id = 0,
    required this.measures,
  });

  static ExerciseLog fromExercise(Exercise exercise, {
    List<int> measures = const [],
  }) {
    final log = ExerciseLog(measures: measures);
    log.exercise = exercise;
    return log;
  }

  static ExerciseLog fromTemplate(ExerciseTemplate template) {
    final log =  ExerciseLog(
      measures: template.measures,
    );
    log.exercise = template.exercise;
    for (final setT in template.sets) {
      log.sets.add(setT.asLog);
    }

    return log;
  }

  @Transient()
  @override
  ExerciseLog get asLog => this;

  @Transient()
  @override
  ExerciseTemplate get asTemplate => ExerciseTemplate.fromLog(this);

  @override
  void removeFromDb() {
    for (final s in sets) {
      s.removeFromDb();
    }
    if (id == 0) return;
    Boxes.exerciseLogs.remove(id);
  }
}

@Entity()
class ExerciseTemplate implements AbstractExercise {
  @Id()
  @override
  int id;

  final workoutTemplate = ToOne<WorkoutTemplate>();

  @Transient()
  @override
  AbstractWorkout? get backlink => workoutTemplate.target;

  @Backlink('exerciseTemplate')
  @override
  final ToMany<SetTemplate> sets = ToMany<SetTemplate>();

  @Transient()
  List<int>? removedSets = [];

  final ToOne<Exercise> exerciseRelation = ToOne<Exercise>();

  @Transient()
  @override
  Exercise? get exercise => exerciseRelation.target;
  set exercise(Exercise? value) => exerciseRelation.target = value;

  @override
  final List<int> measures;

  @Transient()
  @override
  Duration? rest;
  int? get dbRest => rest?.inSeconds;
  set dbRest(int? value) => rest = value != null ? Duration(seconds: value) : null;

  int orderIndex;

  ExerciseTemplate({
    this.id = 0,
    this.removedSets,
    required this.measures,
    this.rest,
    this.orderIndex = 0,
  });

  static ExerciseTemplate fromExercise(Exercise exercise, {
    List<int> measures = const [],
    Duration? rest,
  }) {
    final template = ExerciseTemplate(
      measures: measures,
      rest: rest,
    );
    template.exercise = exercise;
    return template;
  }

  static ExerciseTemplate fromLog(ExerciseLog log, {
    Duration? rest,
  }) {
    final template = ExerciseTemplate(
      measures: log.measures,
      rest: rest,
    );
    template.exercise = log.exercise;
    for (final setL in log.sets) {
      template.sets.add(setL.asTemplate);
    }

    return template;
  }

  ExerciseTemplate copyWith({
    List<int>? measures,
    Duration? rest,
    int? orderIndex,
    required List<SetTemplate> sets,
  }) {
    final template = ExerciseTemplate(
      id: id,
      measures: measures ?? this.measures,
      rest: rest ?? this.rest,
      orderIndex: orderIndex ?? this.orderIndex,
    );
    template.exercise = exercise;
    template.sets.addAll(sets);

    return template;
  }

  @Transient()
  @override
  ExerciseTemplate get asTemplate => this;

  @Transient()
  @override
  ExerciseLog get asLog => ExerciseLog.fromTemplate(this);

  @override
  void removeFromDb() {
    for (final s in sets) {
      s.removeFromDb();
    }
    if (id == 0) return;
    Boxes.exerciseTemplates.remove(id);
  }
}

enum Measure {
  reps,
  weight,
  duration,
  distance,
}
