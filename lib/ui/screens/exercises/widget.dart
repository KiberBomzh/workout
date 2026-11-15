import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';


class ExercisesWidget extends StatelessWidget {
  const ExercisesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Exercise>>(
      stream: Boxes.exercises.query()
        .watch(triggerImmediately: true)
        .map((query) => query.find()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final exercises = snapshot.data!;
        return ListView.builder(
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            final exercise = exercises[index];

            return Container(
              padding: const .all(5),
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text(exercise.name),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => Boxes.exercises.remove(exercise.id),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
