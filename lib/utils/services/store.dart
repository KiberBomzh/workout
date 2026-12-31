import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:workout/objectbox.g.dart';

import 'package:workout/data/set.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/data/settings.dart';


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

  Boxes.init(_store);
}


class Boxes {
  static late final Box<Exercise> exercises;
  static late final Box<PlannedWorkout> plannedWorkouts;

  static late final Box<WorkoutLog> workoutLogs;
  static late final Box<ExerciseLog> exerciseLogs;
  static late final Box<SetLog> setLogs;

  static late final Box<WorkoutTemplate> workoutTemplates;
  static late final Box<ExerciseTemplate> exerciseTemplates;
  static late final Box<SetTemplate> setTemplates;

  static late final Box<AppearanceSettings> appearanceSettings;
  static late final Box<BehaviorSettings> behaviorSettings;


  static void init(Store store) {
    exercises = store.box();
    plannedWorkouts = store.box();

    workoutLogs = store.box();
    exerciseLogs = store.box();
    setLogs = store.box();

    workoutTemplates = store.box();
    exerciseTemplates = store.box();
    setTemplates = store.box();

    appearanceSettings = store.box();
    behaviorSettings = store.box();
  }
}
