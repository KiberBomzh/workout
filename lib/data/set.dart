import 'package:material_ui/material_ui.dart';
import 'package:objectbox/objectbox.dart';

import './exercise.dart';


@Entity()
class SetLog {
  @Id()
  int id;

  final ToOne<ExerciseLog> exerciseLog = ToOne<ExerciseLog>();

  final int? reps;
  final double? weight; // in kilograms
  final int? duration; // in seconds
  final double? distance; // in meters

  @Transient()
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

  SetLog({
    this.id = 0,
    this.reps,
    this.weight,
    this.duration,
    this.distance,
    this.effort,
  });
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
