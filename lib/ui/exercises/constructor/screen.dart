import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';
import './widget.dart';


class ExerciseConstructorScreen extends StatelessWidget {
  final Exercise? exercise;
  final Exercise? parent;

  const ExerciseConstructorScreen({
    super.key,
    this.exercise,
    this.parent,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const .all(5),
        child: ExerciseConstructor(
          exercise: exercise,
          parent: parent,
          onCancel: () => Navigator.pop(context),
          onDone: (exercise) {
            Boxes.exercises.put(exercise);
            Navigator.pop(context);
          },
        ),
      ),
    ),
  );
}
