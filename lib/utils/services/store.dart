import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:workout/objectbox.g.dart';

import 'package:workout/data/set.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/workout.dart';


late final Store _store;

Future<void> initStore() async {
  late final Directory dir;
  if (Platform.isLinux) { // Target platform is Android
    dir = Directory('/tmp/workout'); // So it's need only for developing
    if (!await dir.exists()) {
      await dir.create();
    }
  } else if (Platform.isAndroid) {
    dir = await getApplicationDocumentsDirectory();
  }

  _store = await openStore(
    directory: '${dir.path}/objectbox',
  );

  Boxes.exercises = _store.box<Exercise>();
  Boxes.workoutLogs = _store.box<WorkoutLog>();
  Boxes.workoutTemplates = _store.box<WorkoutTemplate>();
  Boxes.setTemplates = _store.box<SetTemplate>();
}


class Boxes {
  static late final Box<Exercise> exercises;
  static late final Box<WorkoutLog> workoutLogs;
  static late final Box<WorkoutTemplate> workoutTemplates;
  static late final Box<SetTemplate> setTemplates;
}
