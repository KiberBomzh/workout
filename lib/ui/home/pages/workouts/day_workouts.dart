import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import './workouts_container.dart';
import 'package:workout/ui/workouts/screen.dart';
import 'package:workout/ui/workouts/widget.dart';
import 'package:workout/ui/workouts/constructor/screen.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class DayWorkouts extends StatelessWidget {
  final VoidCallback? onNeedResetDate;
  final DateTime date;

  const DayWorkouts({
    super.key,
    required this.date,
    this.onNeedResetDate,
  });

  void _startWorkout(BuildContext context) {
    Navigator.push(context,
      MaterialPageRoute(
        builder: (context) => WorkoutConstructorScreen(
          mode: .logConstructor,
        ),
      )
    );
    onNeedResetDate?.call();
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutsContainer(
      headTitle: "Workouts",
      headOnTap: () => Navigator.push(context,
        MaterialPageRoute(
          builder: (context) => WorkoutsScreen(
            title: "Workouts",
            query: Boxes.workoutLogs.query(),
            onTap: (workout) => Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => WorkoutConstructorScreen(
                  workout: workout,
                  mode: .logViewer,
                ),
              ),
            ),
          ),
        ),
      ),
      headActions: [
        IconButton(
          onPressed: () => _startWorkout(context),
          icon: const Icon(Icons.add),
        ),
      ],
      child: WorkoutsWidget(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        query: Boxes.workoutLogs.query(WorkoutLog_.date.betweenDate(
          date.copyWith(
            hour: 0,
            minute: 0,
            second: 0,
          ),
          date.copyWith(
            hour: 23,
            minute: 59,
            second: 59,
          ),
        )),
        onTap: (workout) => Navigator.push(context,
          MaterialPageRoute(
            builder: (context) => WorkoutConstructorScreen(
              workout: workout,
              mode: .logViewer,
            ),
          ),
        ),
        ifEmptyWidget: Center(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            ),
            onPressed: () => _startWorkout(context),
            child: Text("Start workout"),
          ),
        ),
      ),
    );
  }
}

