import 'package:material_ui/material_ui.dart';

import './exercise.dart';
import './exercise_constructor.dart';
import 'package:workout/ui/exercises/screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class WorkoutConstructor extends StatefulWidget {
  final WorkoutLog? workout;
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
  final List<ExerciseLog> _exercises = [];
  final List<ExerciseLog> _finishedExercises = [];
  ExerciseLog? _currentExercise;

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      _finishedExercises.addAll(widget.workout!.exercises);
    }
  }

  void addNewExercise(VoidCallback? startExerciseStopwatch) {
    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => ExercisesScreen(
          onPressed: (Exercise exercise) async {
            final result = await showModalBottomSheet<Measurements?>(
              context: context,
              builder: (context) {
                return Container(
                  height: MediaQuery.of(context).size.height * 0.5,
                  width: double.infinity,
                  padding: const .all(10),
                  child: ExerciseLogConstructor(
                    onCancel: () => Navigator.pop(context),
                    onDone: (m) => Navigator.pop(context, m),
                  ),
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
                final exerciseL = ExerciseLog.fromExercise(exercise);
                final measurements = result;
                if (measurements.reps) {
                  exerciseL.measures.add(Measure.reps.index);
                }
                if (measurements.weight) {
                  exerciseL.measures.add(Measure.weight.index);
                }
                if (measurements.distance) {
                  exerciseL.measures.add(Measure.distance.index);
                }
                if (measurements.duration) {
                  exerciseL.measures.add(Measure.duration.index);
                }

                if (_exercises.isEmpty && _currentExercise == null) {
                  _currentExercise = exerciseL;
                  startExerciseStopwatch?.call();
                } else {
                  _exercises.add(exerciseL);
                }
              });
              Navigator.pop(context);
            }
          }
        ),
      ),
    );
  }

  void finish(Duration totalElapsed) {
    final workout = WorkoutLog(
      durationInSeconds: totalElapsed.inSeconds,
      date: DateTime.now().subtract(totalElapsed),
    );
    workout.exercises.addAll(_finishedExercises);
    Boxes.workouts.put(workout);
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
          child: ExerciseLogWidget(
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
              child: ExerciseLogWidget(
                exercise: _currentExercise!,
                isCurrent: true,
                onAddNewSet: widget.onAddNewSet,
                onFinish: () => setState(() {
                  _finishedExercises.add(_currentExercise!);
            
                  ExerciseLog? first;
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
              child: ExerciseLogWidget(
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

