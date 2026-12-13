import 'package:material_ui/material_ui.dart';

import 'package:workout/utils/services/store.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';


class Database extends StatefulWidget {
  const Database({super.key});

  @override
  State<Database> createState() => _DatabaseState();
}
class _DatabaseState extends State<Database> {
  late List<WorkoutTemplate> _workoutTemplates;
  late List<ExerciseTemplate> _exerciseTemplates;
  late List<SetTemplate> _setTemplates;
  bool _isLoading = false;

  // late List<WorkoutLog> workoutLogs;
  // late List<ExerciseLog> exerciseLogs;
  // late List<SetLog> setLogs;

  @override
  void initState() {
    super.initState();
    _updateLists();
  }

  Future<void> _updateLists() async {
    setState(() => _isLoading = true);

    _workoutTemplates = await Boxes.workoutTemplates.getAllAsync();
    _exerciseTemplates = await Boxes.exerciseTemplates.getAllAsync();
    _setTemplates = await Boxes.setTemplates.getAllAsync();

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Database'),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return DefaultTabController(
      initialIndex: 1,
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Database'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Workout templates'),
              Tab(text: 'Exercise templates'),
              Tab(text: 'Set templates'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: _workoutTemplates.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: WorkoutW(_workoutTemplates[index]),
                );
              },
            ),

            ListView.builder(
              itemCount: _exerciseTemplates.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: ExerciseW(_exerciseTemplates[index]),
                );
              },
            ),

            ListView.builder(
              itemCount: _setTemplates.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: SetW(_setTemplates[index]),
                );
              },
            ),
          ],
        ),
      ),
    );

  }
}

class WorkoutW extends StatelessWidget {
  final AbstractWorkout workout;

  const WorkoutW(this.workout, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainer,
      children: [
        Text('id: ${workout.id}'),
        Text('name: ${workout.name}'),
        Text('duration: ${workout.durationStr}'),
        Text('data: ${workout.date}'),
        Column(
          spacing: 10,
          children: [
            Text('exercises:'),
            ...workout.exercises.map((e) => ExerciseW(e)),
          ],
        ),
      ],
    );
  }
}
class ExerciseW extends StatelessWidget {
  final AbstractExercise exercise;

  const ExerciseW(this.exercise, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      children: [
        Text('id: ${exercise.id}'),
        Text('backlink id: ${exercise.backlink?.id}'),
        Text('exercise target name: ${exercise.exercise?.name}'),
        Text('rest: ${exercise.rest}'),
        Column(
          crossAxisAlignment: .start,
          children: [
            Text('measures:'),
            ...exercise.measures.map((measureIndex) => Text('${Measure.values[measureIndex]}')),
          ],
        ),
        Column(
          spacing: 5,
          children: [
            Text('sets:'),
            ...exercise.sets.map((s) => SetW(s)),
          ],
        ),
      ],
    );
  }
}
class SetW extends StatelessWidget {
  final AbstractSet set;

  const SetW(this.set, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      children: [
        Text('id: ${set.id}'),
        Text('backlink id: ${set.backlink?.id}'),
        Text('reps: ${set.reps}'),
        Text('weigth: ${set.weight}'),
        Text('duration: ${set.duration}'),
        Text('distance: ${set.distance}'),
        Text('effort: ${set.effort}'),
        Text('rest: ${set.rest}'),
      ],
    );
  }
}

class ColumnContainer extends StatelessWidget {
  final List<Widget> children;
  final Color color;

  const ColumnContainer({
    super.key,
    required this.children,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(10),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: .circular(8),
        color: color,
      ),
      child: Column(
        spacing: 10,
        crossAxisAlignment: .start,
        children: children,
      ),
    );
  }
}
