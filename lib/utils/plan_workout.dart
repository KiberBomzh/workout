import 'package:material_ui/material_ui.dart';

import 'package:workout/ui/workouts/widget.dart';
import 'package:workout/ui/workouts/constructor/screen.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


Future<void> planWorkout({
  required BuildContext context,
  required DateTime date,
}) async {
  final result = await showModalBottomSheet<WorkoutTemplate?>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      snap: true,
      snapSizes: [0.4, 0.9],
      initialChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const .all(10),
        children: [
          Container(
            height: 8,
            margin: .symmetric(vertical: 10, horizontal: MediaQuery.of(context).size.width * 0.4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: .circular(10),
            ),
          ),
          Align(
            alignment: .centerLeft,
            child: Text("Plan workout",
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 20),

          WorkoutsWidget(
            query: Boxes.workoutTemplates.query(),
            onTap: (t) => Navigator.pop(context, t.asTemplate),
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            ifEmptyWidget: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (context) => WorkoutConstructorScreen(
                      mode: .templateConstructor,
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: Text("Create new template"),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  if (result == null) return;

  final p = PlannedWorkout(date: date);
  p.template.target = result;
  Boxes.plannedWorkouts.put(p);
}
