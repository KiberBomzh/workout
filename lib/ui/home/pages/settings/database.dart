import 'package:material_ui/material_ui.dart';

import 'package:workout/utils/services/store.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';


enum DatabaseMode {
  logs,
  templates,
  exercises;

  // ignore: non_constant_identifier_names
  String to_string() => switch (this) {
    .logs => "Logs",
    .templates => "Templates",
    .exercises => "Exercises",
  };
}
class Database extends StatefulWidget {
  const Database({super.key});

  @override
  State<Database> createState() => _DatabaseState();
}
class _DatabaseState extends State<Database> {
  DatabaseMode _currentMode = .exercises;
  bool _isLoading = true;
  bool _showModeSwitcher = false;

  late List<AbstractWorkout> _workouts;
  late List<AbstractExercise> _exercises;
  late List<AbstractSet> _sets;
  late List<Exercise> _exerciseNodes;

  @override
  void initState() {
    super.initState();
    _updateData();
  }

  Future<void> _updateData() async {
    setState(() => _isLoading = true);

    await switch (_currentMode) {
      .templates => _updateListsTemplate(),
      .logs => _updateListsLog(),
      .exercises => _updateExercises(),
    };

    setState(() => _isLoading = false);
  }

  Future<void> _updateListsTemplate() async {
    _workouts = await Boxes.workoutTemplates.getAllAsync();
    _exercises = await Boxes.exerciseTemplates.getAllAsync();
    _sets = await Boxes.setTemplates.getAllAsync();
  }
  Future<void> _updateListsLog() async {
    _workouts = await Boxes.workoutLogs.getAllAsync();
    _exercises = await Boxes.exerciseLogs.getAllAsync();
    _sets = await Boxes.setLogs.getAllAsync();
  }

  Future<void> _updateExercises() async {
    _exerciseNodes = await Boxes.exercises.getAllAsync();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _DatabaseScaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return switch (_currentMode) {
      .logs || .templates => _buildLists(),
      .exercises => _buildExercises(),
    };
  }

  Widget _buildLists() {
    return DefaultTabController(
      initialIndex: 0,
      length: 3,
      child: _DatabaseScaffold(
        actions: _buildActions(),
        tabBar: TabBar(
          tabs: [
            Tab(text: 'Workouts'),
            Tab(text: 'Exercises'),
            Tab(text: 'Sets'),
          ],
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: _workouts.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: WorkoutW(_workouts[index], onDelete: _updateData),
                );
              },
            ),

            ListView.builder(
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: ExerciseW(_exercises[index], onDelete: _updateData),
                );
              },
            ),

            ListView.builder(
              itemCount: _sets.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const .all(10),
                  child: SetW(_sets[index], onDelete: _updateData),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExercises() {
    return _DatabaseScaffold(
      actions: _buildActions(),
      body: ListView.builder(
        itemCount: _exerciseNodes.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const .all(10),
            child: ExerciseNodeW(_exerciseNodes[index], onDelete: _updateData)
          );
        },
      ),
    );
  }

  List<Widget> _buildActions() => [
    if (_showModeSwitcher)
      SegmentedButton<DatabaseMode>(
        showSelectedIcon: false,
        selected: {_currentMode},
        onSelectionChanged: (newSelection) {
          setState(() => _currentMode = newSelection.first);
          _updateData();
        },
        segments: DatabaseMode.values.map((v) => ButtonSegment<DatabaseMode>(
          value: v,
          label: Text(v.to_string()),
        )).toList(),
      ),

    IconButton(
      icon: Icon(_showModeSwitcher
        ? Icons.chevron_right
        : Icons.chevron_left
      ),
      onPressed: () => setState(() => _showModeSwitcher = !_showModeSwitcher),
    ),
    IconButton(
      icon: const Icon(Icons.update),
      onPressed: _updateData,
    ),
  ];
}

class _DatabaseScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? tabBar;
  final List<Widget>? actions;

  const _DatabaseScaffold({
    required this.body,
    this.tabBar,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Database'),
        actions: actions,
        bottom: tabBar,
      ),
      body: body,
    );
  }
}

class ExerciseNodeW extends StatelessWidget {
  final Exercise exercise; 
  final VoidCallback? onDelete;

  const ExerciseNodeW(this.exercise, {
    super.key,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainer,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.delete),
          label: Text("Delete from db"),
          onPressed: () {
            Boxes.exercises.remove(exercise.id);
            onDelete?.call();
          },
        ),
        Text('id: ${exercise.id}'),
        Text('name: ${exercise.name}'),
        Container(
          padding: const .all(10),
          decoration: BoxDecoration(
            borderRadius: .circular(8),
            color: Theme.of(context).colorScheme.surfaceContainerLow,
          ),
          child: Text('description: ${exercise.description}'),
        ),
        ColumnContainer(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          children: [
            Text('primary muscles:'),
            ...exercise.primaryMuscles.map((mId) => Text(Muscle.fromId(mId).to_string())),
          ],
        ),
        ColumnContainer(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          children: [
            Text('secondary muscles:'),
            ...exercise.secondaryMuscles.map((mId) => Text(Muscle.fromId(mId).to_string())),
          ],
        ),
        Text('parent id: ${exercise.parent.target?.id}'),
        Column(
          spacing: 10,
          children: [
            Text('children:'),
            ...exercise.children.map((e) => Container(
              padding: const .all(10),
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: ExerciseNodeW(e, onDelete: onDelete),
            )),
          ],
        ),
        Column(
          spacing: 10,
          children: [
            Text('used in logs:'),
            ...exercise.usedInLogs.map((e) => Container(
              padding: const .all(10),
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: ExerciseW(e, onDelete: onDelete),
            )),
          ],
        ),
        Column(
          spacing: 10,
          children: [
            Text('used in templates:'),
            ...exercise.usedInTemplates.map((e) => Container(
              padding: const .all(10),
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: ExerciseW(e, onDelete: onDelete),
            )),
          ],
        ),
      ],
    );
  }
}

class WorkoutW extends StatelessWidget {
  final AbstractWorkout workout;
  final VoidCallback? onDelete;

  const WorkoutW(this.workout, {
    super.key,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainer,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.delete),
          label: Text("Delete from db"),
          onPressed: () {
            if (workout.isTemplate) {
              Boxes.workoutTemplates.remove(workout.id);
            } else if (workout.isLog) {
              Boxes.workoutLogs.remove(workout.id);
            }
            onDelete?.call();
          },
        ),
        Text('id: ${workout.id}'),
        Text('name: ${workout.name}'),
        Text('duration: ${workout.durationStr}'),
        Text('date: ${workout.date}'),
        Column(
          spacing: 10,
          children: [
            Text('exercises:'),
            ...workout.exercises.map((e) => ExerciseW(e, onDelete: onDelete)),
          ],
        ),
      ],
    );
  }
}
class ExerciseW extends StatelessWidget {
  final AbstractExercise exercise;
  final VoidCallback? onDelete;

  const ExerciseW(this.exercise, {
    super.key,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.delete),
          label: Text("Delete from db"),
          onPressed: () {
            if (exercise is ExerciseTemplate) {
              Boxes.exerciseTemplates.remove(exercise.id);
            } else if (exercise is ExerciseLog) {
              Boxes.exerciseLogs.remove(exercise.id);
            }
            onDelete?.call();
          },
        ),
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
            ...exercise.sets.map((s) => SetW(s, onDelete: onDelete)),
          ],
        ),
      ],
    );
  }
}
class SetW extends StatelessWidget {
  final AbstractSet set;
  final VoidCallback? onDelete;

  const SetW(this.set, {
    super.key,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ColumnContainer(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.delete),
          label: Text("Delete from db"),
          onPressed: () {
            if (set is SetTemplate) {
              Boxes.setTemplates.remove(set.id);
            } else if (set is SetLog) {
              Boxes.setLogs.remove(set.id);
            }
            onDelete?.call();
          },
        ),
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
