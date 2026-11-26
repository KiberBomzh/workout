import 'package:material_ui/material_ui.dart';

import 'package:workout/utils/services/store.dart';
import './widget.dart';


class ExerciseConstructorScreen extends StatelessWidget {
  const ExerciseConstructorScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const .all(10),
        child: ExerciseConstructor(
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
