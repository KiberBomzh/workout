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

  @Transient()
  List<Measure> measures;
  List<int> get dbMeasures => measures.map((m) => m.index).toList();
  set dbMeasures(List<int> value) => measures = value.map((i) => Measure.values[i]).toList();

  Exercise({
    this.id = 0,
    required this.name,
    required this.description,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    this.measures = const [],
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
  Duration? rest;
  int? get dbRest => rest?.inSeconds;
  set dbRest(int? value) => rest = value != null ? Duration(seconds: value) : null;

  final int durationInSeconds;

  @Transient()
  Duration get duration => Duration(seconds: durationInSeconds);

  @Transient()
  String get durationStr {
    final duration = this.duration.toString();
    final endIndex = duration.indexOf('.');
    int startIndex = duration.indexOf(':') + 1;
    if (!duration.startsWith('0')) startIndex = 0;
    return duration.substring(startIndex, endIndex);
  }

  ExerciseLog({
    this.id = 0,
    required this.measures,
    this.rest,
    required this.durationInSeconds,
  });

  static ExerciseLog fromExercise(Exercise exercise, {
    List<int> measures = const [],
    required Duration duration,
  }) {
    final log = ExerciseLog(
      measures: measures,
      durationInSeconds: duration.inSeconds,
    );
    log.exercise = exercise;
    return log;
  }

  static ExerciseLog fromTemplate(ExerciseTemplate template, {
    required Duration duration,
  }) {
    final log =  ExerciseLog(
      measures: template.measures,
      rest: template.rest,
      durationInSeconds: duration.inSeconds,
    );
    log.exercise = template.exercise;
    for (final setT in template.sets) {
      log.sets.add(setT.asLog);
    }

    return log;
  }

  ExerciseLog copyWith({
    List<int>? measures,
    Duration? rest,
    Duration? duration,
    List<SetLog>? sets,
  }) {
    final log = ExerciseLog(
      measures: measures ?? this.measures,
      rest: rest ?? this.rest,
      durationInSeconds: duration?.inSeconds ?? durationInSeconds,
    );
    log.exercise = exercise;
    log.sets.addAll(
      sets ?? this.sets.map((s) => s.copyWith())
    );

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

  static ExerciseTemplate fromLog(ExerciseLog log) {
    final template = ExerciseTemplate(
      measures: log.measures,
      rest: log.rest,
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
    List<SetTemplate>? sets,
  }) {
    final template = ExerciseTemplate(
      measures: measures ?? this.measures,
      rest: rest ?? this.rest,
    );
    template.exercise = exercise;
    template.sets.addAll(
      sets ?? this.sets.map((s) => s.copyWith())
    );

    return template;
  }

  @Transient()
  @override
  ExerciseTemplate get asTemplate => this;

  @Transient()
  @override
  ExerciseLog get asLog => ExerciseLog.fromTemplate(this, duration: Duration());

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
