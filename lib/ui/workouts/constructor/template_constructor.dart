import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';

import 'package:workout/ui/exercises/screen.dart';

import 'package:workout/utils/ask_before.dart';
import 'package:workout/utils/services/store.dart';

import './bottom_bar.dart';
import './exercise.dart';
import './exercise_constructor.dart';
import './set.dart';
import './set_constructor.dart';


class WorkoutTemplateConstructor extends StatefulWidget {
  final WorkoutTemplate? workout;
  final String Function() getCurrentWorkoutName;
  final Color Function() getCurrentWorkoutColor;
  final void Function(WorkoutTemplate) onStartWorkout;
  final VoidCallback? onFinish;

  const WorkoutTemplateConstructor({
    super.key,
    this.workout,
    required this.getCurrentWorkoutName,
    required this.getCurrentWorkoutColor,
    required this.onStartWorkout,
    this.onFinish,
  });

  @override
  State<WorkoutTemplateConstructor> createState() => _WorkoutTemplateConstructorState();
}
class _WorkoutTemplateConstructorState extends State<WorkoutTemplateConstructor> {
  late final List<ExerciseTemplate> _exercises;

  final List<ExerciseTemplate> _removedExercises = [];
  final List<SetTemplate> _removedSets = [];

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      // for ignoring cashed data in exercises and sets
      final workout = Boxes.workoutTemplates.get(widget.workout!.id);
      _exercises = workout!.exercises.toList()
        ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    } else {
      _exercises = [];
    }
  }

  WorkoutTemplate _finish() {
    final WorkoutTemplate workout;
    if (widget.workout != null) {
      workout = widget.workout!;
    } else {
      workout = WorkoutTemplate();
    }
    workout.exercises.clear();
    workout.exercises.addAll(_exercises);
    workout.name = widget.getCurrentWorkoutName();
    workout.color = widget.getCurrentWorkoutColor();
    return workout;
  }

  void _applyChangesToDb(WorkoutTemplate workout) {
    for (final e in workout.exercises) {
      for (final s in e.sets) {
        Boxes.setTemplates.put(s);
      }
      Boxes.exerciseTemplates.put(e);
    }
    for (final s in _removedSets) {
      s.removeFromDb();
    }
    for (final e in _removedExercises) {
      e.removeFromDb();
    }
  }

  void _saveTemplate() {
    for (int i = 0; i < _exercises.length; i++) {
      final e = _exercises[i];
      e.orderIndex = i;
    }

    final workout = _finish();
    _applyChangesToDb(workout);

    Boxes.workoutTemplates.put(workout);
    Navigator.pop(context);
    widget.onFinish?.call();
  }

  void _addNewExercise() => Navigator.push(context,
    MaterialPageRoute(
      builder: (context) => ExercisesScreen(
        onPressed: (Exercise exercise) async {
          final result = await showModalBottomSheet<ExerciseTemplate?>(
            context: context,
            isScrollControlled: true,
            builder: (context) => ExerciseTemplateConstructor(
              exercise: exercise,
              onCancel: () => Navigator.pop(context),
              onDone: (e) => Navigator.pop(context, e),
            ),
          );
          if (context.mounted && result != null) {
            setState(() {
              final exerciseTemplate = result;
              _exercises.add(exerciseTemplate);
            });
            Navigator.pop(context);
          }
        },
      ),
    ),
  );

  void _reorderExercises(int oldIndex, int newIndex) => setState(() {
    final exercise = _exercises.removeAt(oldIndex);
    _exercises.insert(newIndex, exercise);
  });

  void _deleteExercise(int index) => setState(() {
    final e = _exercises.removeAt(index);
    _removedExercises.add(e);
  });

  void _deleteSet(int index, ExerciseTemplate exercise) => setState(() {
    final s = exercise.sets.removeAt(index);
    _removedSets.add(s);
  });

  Future<void> _editSet(SetTemplate set, ExerciseTemplate exercise) async {
    final maybe = await _setConstructorDialog(set: set, exercise: exercise);
    if (maybe != null) {
      setState(() {});
    }
  }

  Future<void> _copySet(SetTemplate set, ExerciseTemplate exercise) async {
    final newSet = set.copyWith(); // SetConstructor will change the set
    final maybe = await _setConstructorDialog(exercise: exercise, set: newSet);
    if (maybe != null) {
      final set = maybe;
      setState(() => exercise.sets.add(set));
    }
  }

  Future<void> _addNewSet(ExerciseTemplate exercise) async {
    final maybe = await _setConstructorDialog(exercise: exercise);
    if (maybe != null) {
      final set = maybe;
      setState(() => exercise.sets.add(set));
    }
  }

  Future<SetTemplate?> _setConstructorDialog({
    required ExerciseTemplate exercise,
    SetTemplate? set,
  }) => showModalBottomSheet<SetTemplate?>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SetConstructor(
      measures: exercise.measures.map((i) => Measure.values[i]).toList(),
      exerciseRest: exercise.rest,
      setTemplate: set,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _buildExercises(),
        ),

        WorkoutBottomBar(
          children: [
            ElevatedButton(
              onPressed: () => widget.onStartWorkout(_finish()),
              child: Text("Start workout"),
            ),

            const Spacer(),
            IconButton(
              icon: const Icon(Icons.done),
              onPressed: () => askBefore(
                context: context,
                action: _saveTemplate,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addNewExercise,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExercises() {
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      onReorderItem: _reorderExercises,
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        return Padding(
          key: ValueKey(_exercises[index]),
          padding: const .symmetric(horizontal: 5, vertical: 2.5),
          child: ExerciseWidget(
            exercise: _exercises[index],
            color: Theme.of(context).colorScheme.surfaceContainer,
            dragHandle: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_indicator),
            ),
            onDelete: () => _deleteExercise(index),
            child:_buildSets(_exercises[index]), 
          ),
        );
      },
    );
  }

  Widget _buildSets(ExerciseTemplate exercise) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(bottom: .circular(8)),
      ),
      child: Column(
        children: [
          ...exercise.sets.asMap().entries.map<Widget>((entry) {
            final index = entry.key;
            final set = entry.value;

            return Dismissible(
              key: ValueKey(set),
              onDismissed: (direction) => _deleteSet(index, exercise),
              confirmDismiss: (direction) async {
                bool dismiss = false;
                await askBefore(
                  context: context,
                  action: () => dismiss = true,
                );
                return dismiss;
              },
              child: SetWidget(
                set: set,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                index: (index + 1).toString(),
                onEdit: () => _editSet(set, exercise),
                onTap: () => _copySet(set, exercise),
              ),
            );
          }),

          Padding(
            padding: const .only(top: 10),
            child: InkWell(
              borderRadius: .circular(8),
              onTap: () => _addNewSet(exercise),
              child: Container(
                padding: const .all(10),
                width: double.infinity,
                child: Center(
                  child: const Icon(Icons.add),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
