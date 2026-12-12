import 'package:material_ui/material_ui.dart';

import './workouts_container.dart';
import 'package:workout/ui/workouts/screen.dart';
import 'package:workout/ui/workouts/widget.dart';
import 'package:workout/ui/workouts/constructor/screen.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class WorkoutTemplates extends StatelessWidget {
  const WorkoutTemplates({super.key});

  void _createNew(BuildContext context) {
    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => WorkoutConstructorScreen(
          template: true,
          showTimers: false,
          onFinish: _saveTemplate,
        ),
      )
    );
  }

  void _saveTemplate(WorkoutTemplate template, Duration? totalDuration) {
    if (totalDuration == null) {
      Boxes.workoutTemplates.put(template);
    } else {
      final log = WorkoutLog.fromTemplate(template,
        duration: totalDuration,
      );
      Boxes.workoutLogs.put(log);
    }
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
                builder: (context) => WorkoutConstructorScreen.templateViewer(workout,
                  onFinish: _saveTemplate,
                ),
              ),
            ),
            onDelete: (workout) {
              final template = workout.asTemplate;
              Boxes.workoutLogs.remove(template.id);
            },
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
            builder: (context) => WorkoutConstructorScreen.templateViewer(workout,
              onFinish: _saveTemplate,
            ),
          ),
        ),
        onDelete: (workout) {
          final template = workout.asTemplate;
          Boxes.workoutTemplates.remove(template.id);
        },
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

