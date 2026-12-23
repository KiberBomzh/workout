import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import 'package:workout/ui/workouts/constructor/screen.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/ask_before.dart';


class PlannedWorkouts extends StatelessWidget {
  final QueryBuilder<PlannedWorkout> query;

  const PlannedWorkouts({
    super.key,
    required this.query,
  });

  void _deletePlanned(PlannedWorkout p) => Boxes.plannedWorkouts.remove(p.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: query
        .order(PlannedWorkout_.date)
        .watch(triggerImmediately: true)
        .map((query) => query.find()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final planned = snapshot.data!;
        if (planned.isEmpty) {
          return const Center(
            child: Text("There's no planned workouts..."),
          );
        }

        return Column(
          spacing: 10,
          children: planned.map((p) {
            return Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              clipBehavior: .antiAlias,
              borderRadius: .circular(8),
              child: InkWell(
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (context) => WorkoutConstructorScreen(
                      workout: p.template.target,
                      mode: .templateConstructor,
                      onFinish: (mode) {
                        if (mode == .logConstructor) _deletePlanned(p);
                      },
                    ),
                  ),
                ),
                child: Padding(
                  padding: const .all(10),
                  child: Row(
                    children: [
                      Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: p.template.target!.color,
                          shape: .circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(p.template.target?.name ?? ''),
                      const Spacer(),

                      Text("${p.date.day}.${p.date.month}"),
                      const SizedBox(width: 5),
                      IconButton(
                        onPressed: () => askBefore(
                          context: context,
                          action: () => _deletePlanned(p),
                        ),
                        icon: const Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
