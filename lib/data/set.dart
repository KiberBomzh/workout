import 'package:material_ui/material_ui.dart';
import 'package:objectbox/objectbox.dart';
import 'package:workout/utils/services/store.dart';

import './exercise.dart';


abstract class AbstractSet {
  int get id;
  int? get reps;
  double? get weight;
  int? get duration;
  double? get distance;
  Effort? get effort;
  Duration? get rest;

  AbstractExercise? get backlink;

  SetLog get asLog;
  SetTemplate get asTemplate;

  void removeFromDb();
}

@Entity()
class SetLog implements AbstractSet {
  @Id()
  @override
  int id;

  final ToOne<ExerciseLog> exerciseLog = ToOne<ExerciseLog>();

  @Transient()
  @override
  AbstractExercise? get backlink => exerciseLog.target;


  @override
  final int? reps;

  @override
  final double? weight; // in kilograms

  @override
  final int? duration; // in seconds

  @override
  final double? distance; // in meters

  @Transient()
  @override
  Effort? effort;
  int? get dbEffort {
    return effort?.index;
  }
  set dbEffort(int? value) {
    if (value == null) {
      effort = null;
    } else {
      effort = Effort.values[value];
    }
  }

  @Transient()
  @override
  Duration? rest;
  int? get dbRest => rest?.inSeconds;
  set dbRest(int? value) => rest = value != null ? Duration(seconds: value) : null;

  SetLog({
    this.id = 0,
    this.reps,
    this.weight,
    this.duration,
    this.distance,
    this.effort,
    this.rest,
  });

  static SetLog fromTemplate(SetTemplate template) {
    return SetLog(
      reps: template.reps,
      weight: template.weight,
      duration: template.duration,
      distance: template.distance,
      effort: template.effort,
      rest: template.rest,
    );
  }

  SetLog copyWith({
    int? reps,
    double? weight,
    int? duration,
    double? distance,
    Effort? effort,
    Duration? rest,
  }) => SetLog(
    reps: reps ?? this.reps,
    weight: weight ?? this.weight,
    duration: duration ?? this.duration,
    distance: distance ?? this.distance,
    effort: effort ?? this.effort,
    rest: rest ?? this.rest,
  );

  @Transient()
  @override
  SetLog get asLog => this;

  @Transient()
  @override
  SetTemplate get asTemplate => SetTemplate.fromLog(this);

  @override
  void removeFromDb() {
    if (id == 0) return;
    Boxes.setLogs.remove(id);
  }
}

@Entity()
class SetTemplate implements AbstractSet {
  @Id()
  @override
  int id;

  final ToOne<ExerciseTemplate> exerciseTemplate = ToOne<ExerciseTemplate>();

  @Transient()
  @override
  AbstractExercise? get backlink => exerciseTemplate.target;


  @override
  int? reps;

  @override
  double? weight; // in kilograms

  @override
  int? duration; // in seconds

  @override
  double? distance; // in meters

  @Transient()
  @override
  Effort? effort;
  int? get dbEffort {
    return effort?.index;
  }
  set dbEffort(int? value) {
    if (value == null) {
      effort = null;
    } else {
      effort = Effort.values[value];
    }
  }

  @Transient()
  @override
  Duration? rest;
  int? get dbRest => rest?.inSeconds;
  set dbRest(int? value) => rest = value != null ? Duration(seconds: value) : null;

  SetTemplate({
    this.id = 0,
    this.reps,
    this.weight,
    this.duration,
    this.distance,
    this.effort,
    this.rest,
  });

  static SetTemplate fromLog(SetLog log) {
    return SetTemplate(
      reps: log.reps,
      weight: log.weight,
      duration: log.duration,
      distance: log.distance,
      effort: log.effort,
      rest: log.rest,
    );
  }

  SetTemplate copyWith({
    int? reps,
    double? weight,
    int? duration,
    double? distance,
    Effort? effort,
    Duration? rest,
  }) => SetTemplate(
    reps: reps ?? this.reps,
    weight: weight ?? this.weight,
    duration: duration ?? this.duration,
    distance: distance ?? this.distance,
    effort: effort ?? this.effort,
    rest: rest ?? this.rest,
  );

  @Transient()
  @override
  SetTemplate get asTemplate => this;

  @Transient()
  @override
  SetLog get asLog => SetLog.fromTemplate(this);

  @override
  void removeFromDb() {
    if (id == 0) return;
    Boxes.setTemplates.remove(id);
  }
}

enum Effort {
  easy,
  medium,
  hard,
  max;

  Color getColor() {
    return switch (this) {
      easy => Colors.green,
      medium => Colors.yellow,
      hard => Colors.orange,
      max => Colors.red,
    };
  }

  // ignore: non_constant_identifier_names
  String to_string() {
    return switch (this) {
      easy => "Easy",
      medium => "Medium",
      hard => "Hard",
      max => "Max",
    };
  }
}
