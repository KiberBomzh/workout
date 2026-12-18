import 'package:material_ui/material_ui.dart';

import 'package:workout/data/workout.dart';

import './bottom_bar.dart';
import './exercise.dart';
import './set.dart';


class WorkoutLogViewer extends StatelessWidget {
  final WorkoutLog workout;
  final void Function(WorkoutTemplate) onStartWorkout;

  const WorkoutLogViewer({
    super.key,
    required this.workout,
    required this.onStartWorkout,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: workout.exercises.length,
            itemBuilder: (context, index) {
              final exercise = workout.exercises[index];

              return Padding(
                padding: const .symmetric(horizontal: 5, vertical: 2.5),
                child: ExerciseWidget(
                  exercise: exercise,
                  color: colorScheme.surfaceContainer,
                  dismissable: false,
                  trailing: Container(
                    padding: const .all(5),
                    decoration: BoxDecoration(
                      borderRadius: .circular(6),
                      color: colorScheme.surfaceContainerHighest,
                    ),
                    child: Text("Duration: ${exercise.durationStr}"),
                  ),
                  child: Material(
                    color: colorScheme.surfaceContainerHigh,
                    clipBehavior: .antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: .vertical(bottom: .circular(8)),
                    ),
                    child: Column(
                      children: exercise.sets.asMap().entries.map((entry) {
                        final index = entry.key;
                        final set = entry.value;

                        return Padding(
                          padding: const .all(5),
                          child: SetWidget(
                            set: set,
                            index: (index + 1).toString(),
                            foregroundColor: colorScheme.onSurface,
                            onTap: () {},
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        WorkoutBottomBar(
          children: [
            Container(
              padding: const .all(10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: .circular(8),
              ),
              child: Text("Total duration: ${workout.durationStr}"),
            ),
            const Spacer(),

            ElevatedButton(
              onPressed: () => onStartWorkout(workout.asTemplate),
              child: Text("Start workout"),
            ),
          ],
        ),
      ],
    );
  }
}
