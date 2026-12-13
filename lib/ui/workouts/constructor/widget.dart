import 'package:material_ui/material_ui.dart';

import './exercise.dart';
import './exercise_constructor.dart';
import 'package:workout/ui/exercises/screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class WorkoutConstructor extends StatefulWidget {
  final AbstractWorkout? workout;
  final Function(Duration)? onAddNewSet;
  final Function(bool)? onFinishExerciseHook; // bool = if there's unfinished exercises yet
  final VoidCallback? onSetCurrentExercise; // only if there wasn't finish for exercise before
  final bool template;

  const WorkoutConstructor({
    super.key,
    this.workout,
    this.onAddNewSet,
    this.onFinishExerciseHook,
    this.onSetCurrentExercise,
    this.template = false,
  });

  @override
  State<WorkoutConstructor> createState() => WorkoutConstructorState();
}

class WorkoutConstructorState extends State<WorkoutConstructor> {
  final List<ExerciseTemplate> _exercises = [];
  final List<ExerciseTemplate> _finishedExercises = [];
  ExerciseTemplate? _currentExercise;

  bool get _fromTemplate => widget.workout != null && widget.workout!.isTemplate;
  bool get _fromLog => widget.workout != null && widget.workout!.isLog;
  bool get _fromExisting => (!_template && (_fromTemplate || _fromLog));
  late bool _template = widget.template;

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      if (widget.workout!.isTemplate) {
        final List<ExerciseTemplate> exercises = widget.workout!.exercises
          .map((e) {final t = e.asTemplate; return t.copyWith(sets: t.sets);}).toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        _exercises.addAll(exercises);
        if (!_template) {
          final exercise = _exercises.removeAt(0);
          _currentExercise = exercise;
        }
      } else if (widget.workout!.isLog) {
        _finishedExercises.addAll(widget.workout!.exercises.map((e) => e.asTemplate));
      }
    }
  }

  void addNewExercise() {
    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => ExercisesScreen(
          onPressed: (Exercise exercise) async {
            final result = await showModalBottomSheet<ExerciseTemplate?>(
              context: context,
              isScrollControlled: true,
              builder: (context) {
                return ExerciseTemplateConstructor(
                  exercise: exercise,
                  onCancel: () => Navigator.pop(context),
                  onDone: (e) => Navigator.pop(context, e),
                );
              },
            );
            if (result == null) {
              if (context.mounted) {
                Navigator.pop(context);
              }
              return;
            }

            if (context.mounted) {
              setState(() {
                final exerciseTemplate = result;
                if (_exercises.isEmpty && _currentExercise == null && !_template) {
                  _currentExercise = exerciseTemplate;
                  widget.onSetCurrentExercise?.call();
                } else {
                  exerciseTemplate.orderIndex = _exercises.length;
                  _exercises.add(exerciseTemplate);
                }
              });
              Navigator.pop(context);
            }
          }
        ),
      ),
    );
  }

  void startWorkout() {
    if (widget.workout == null) return;

    setState(() {
      _template = false;
      if (_fromLog && _finishedExercises.isNotEmpty) {
        _currentExercise = _finishedExercises.removeAt(0);
        for (int i = 0; i < _finishedExercises.length; i++) {
          final exercise = _finishedExercises.removeAt(i);
          _exercises.add(exercise);
        }
      } else if (_fromTemplate && _exercises.isNotEmpty) {
        _currentExercise = _exercises.removeAt(0);
      }
    });
    widget.onSetCurrentExercise?.call();
  }

  WorkoutTemplate finish(String name) {
    final WorkoutTemplate workout;
    if (_fromTemplate && _template) {
      workout = widget.workout!.asTemplate;
      workout.name = name;
    } else {
      workout = WorkoutTemplate(name: name);
    }
    final exercises = _template ? _exercises : _finishedExercises;
    for (int i = 0; i < exercises.length; i++) {
      final exercise = exercises[i];
      exercise.orderIndex = i;
      exercise.removedSets?.forEach((setId) {
        if (setId != 0) Boxes.setTemplates.remove(setId);
      });
    }
    workout.exercises.clear();
    workout.exercises.addAll(exercises);
    return workout;
  }

  void _setNewCurrentExercise() {
    ExerciseTemplate? first;
    bool isThereUnfinished = false;
    if (_exercises.isNotEmpty) {
      isThereUnfinished = true;
      first = _exercises.removeAt(0);
    }
    _currentExercise = first;

    widget.onFinishExerciseHook?.call(isThereUnfinished);
  }

  @override
  Widget build(BuildContext context) {
    if (_exercises.isEmpty && _currentExercise == null && _finishedExercises.isEmpty) {
      return Center(
        child: Text("There's no exercises here"),
      );
    }

    return ListView(
      children: [
        ..._finishedExercises.map((exercise) => Padding(
          padding: const .symmetric(horizontal: 5, vertical: 2.5),
          child: ExerciseTemplateWidget(
            exercise: exercise,
            isFinished: true,
          ),
        )),
        const SizedBox(height: 10),

        if (_currentExercise != null)
            Container(
              padding: const .symmetric(horizontal: 5),
              margin: const .only(bottom: 10),
              width: double.infinity,
              child: ExerciseTemplateWidget(
                key: ValueKey(_currentExercise!),
                exercise: _currentExercise!,
                isCurrent: true,
                fromExisting: _fromExisting,
                onAddNewSet: widget.onAddNewSet,
                onDelete: () => setState(() => _setNewCurrentExercise()),
                onFinish: (finishedSets) => setState(() {
                  if (_fromExisting) {
                    final exercise = _currentExercise!
                      .copyWith(sets: finishedSets)
                      ..id = 0;
                    _finishedExercises.add(exercise);
                  } else {
                    _currentExercise!.sets.addAll(finishedSets);
                    _finishedExercises.add(_currentExercise!);
                  }

                  _setNewCurrentExercise();
            
                }),
              ),
            ),

        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (oldIndex, newIndex) {
            setState(() {
              final exercise = _exercises.removeAt(oldIndex);
              _exercises.insert(newIndex, exercise);
            });
          },
          itemCount: _exercises.length,
          itemBuilder: (context, index) {
            return Padding(
              key: ValueKey(_exercises[index]),
              padding: const .symmetric(horizontal: 5, vertical: 2.5),
              child: ExerciseTemplateWidget(
                exercise: _exercises[index],
                isTemplate: _template,
                fromExisting: _fromExisting,
                dragHandle: ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_indicator),
                ),
                onDelete: () => setState(() => _exercises.removeAt(index)),
              ),
            );
          },
        ),
      ],
    );
  }
}

