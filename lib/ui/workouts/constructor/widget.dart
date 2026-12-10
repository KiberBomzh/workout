import 'package:material_ui/material_ui.dart';

import './exercise.dart';
import './exercise_constructor.dart';
import 'package:workout/ui/exercises/screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/workout.dart';


class WorkoutConstructor extends StatefulWidget {
  final AbstractWorkout? workout;
  final Function(Duration)? onAddNewSet;
  final Function(bool)? onFinishExerciseHook; // bool = if there's unfinished exercises yet

  const WorkoutConstructor({
    super.key,
    this.workout,
    this.onAddNewSet,
    this.onFinishExerciseHook,
  });

  @override
  State<WorkoutConstructor> createState() => WorkoutConstructorState();
}

class WorkoutConstructorState extends State<WorkoutConstructor> {
  final List<ExerciseTemplate> _exercises = [];
  final List<ExerciseTemplate> _finishedExercises = [];
  ExerciseTemplate? _currentExercise;

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      _finishedExercises.addAll(widget.workout!.exercises.map((e) => e.asTemplate));
    }
  }

  void addNewExercise(VoidCallback? startExerciseStopwatch) {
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
                if (_exercises.isEmpty && _currentExercise == null) {
                  _currentExercise = exerciseTemplate;
                  startExerciseStopwatch?.call();
                } else {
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

  WorkoutTemplate finish() {
    final workout = WorkoutTemplate();
    workout.exercises.addAll(_finishedExercises);
    return workout;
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
                exercise: _currentExercise!,
                isCurrent: true,
                onAddNewSet: widget.onAddNewSet,
                onFinish: () => setState(() {
                  _finishedExercises.add(_currentExercise!);
            
                  ExerciseTemplate? first;
                  bool isThereUnfinished = false;
                  if (_exercises.isNotEmpty) {
                    isThereUnfinished = true;
                    first = _exercises.removeAt(0);
                  }
                  _currentExercise = first;

                  widget.onFinishExerciseHook?.call(isThereUnfinished);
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
          itemBuilder: (context, index) => Dismissible(
            key: ValueKey(_exercises[index]),
            onDismissed: (direction) {
              setState(() {
                _exercises.removeAt(index);
              });
            },
            child: Padding(
              padding: const .symmetric(horizontal: 5, vertical: 2.5),
              child: ExerciseTemplateWidget(
                exercise: _exercises[index],
                dragHandle: ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_indicator),
                ),
              ),
            )
          ),
        ),
      ],
    );
  }
}

