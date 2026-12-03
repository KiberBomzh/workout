import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/ask_before.dart';


class ExercisesWidget extends StatelessWidget {
  final Function(Exercise)? onPressed;

  const ExercisesWidget({
    super.key,
    this.onPressed,
  });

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

        if (exercises.isEmpty) {
          return Center(
            child: Text("There's nothing here..."),
          );
        }

        return ListView.builder(
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            final exercise = exercises[index];

            return Padding(
              padding: const .symmetric(vertical: 2.5),
              child: Material(
                clipBehavior: .antiAlias,
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: .circular(8),
                ),
                child: InkWell(
                  onTap: (onPressed == null)
                    ? null
                    : () => onPressed?.call(exercise),
                  child: Padding(
                    padding: const .all(5),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Text(exercise.name),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => askBefore(
                            context: context,
                            action: () => Boxes.exercises.remove(exercise.id),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
