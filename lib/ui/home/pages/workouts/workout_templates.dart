import 'package:material_ui/material_ui.dart';

import './workouts_container.dart';
import 'package:workout/ui/workouts/screen.dart';
import 'package:workout/ui/workouts/widget.dart';
import 'package:workout/ui/workouts/constructor/screen.dart';

import 'package:workout/utils/services/store.dart';


class WorkoutTemplates extends StatelessWidget {
  const WorkoutTemplates({super.key});

  void _createNew(BuildContext context) {
    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => WorkoutConstructorScreen(
          mode: .templateConstructor,
        ),
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutsContainer(
      headTitle: "Workout templates",
      headOnTap: () => Navigator.push(context,
        MaterialPageRoute(
          builder: (context) => WorkoutsScreen(
            title: "Templates",
            query: Boxes.workoutTemplates.query(),
            onTap: (workout) => Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => WorkoutConstructorScreen(
                  workout: workout,
                  mode: .templateConstructor,
                ),
              ),
            ),
          ),
        ),
      ),
      headActions: [
        IconButton(
          onPressed: () => _createNew(context),
          icon: const Icon(Icons.add),
        ),
      ],
      child: WorkoutsWidget(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        query: Boxes.workoutTemplates.query(),
        onTap: (workout) => Navigator.push(context,
          MaterialPageRoute(
            builder: (context) => WorkoutConstructorScreen(
              workout: workout,
              mode: .templateConstructor,
            ),
          ),
        ),
        ifEmptyWidget: Center(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            ),
            onPressed: () => _createNew(context),
            child: Text("Create template"),
          ),
        ),
      ),
    );
  }
}

