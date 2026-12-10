import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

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
          onFinish: (workoutTemplate, totalDuration) {
            final log = WorkoutLog.fromTemplate(workoutTemplate,
              duration: totalDuration!,
            );
            Boxes.workoutLogs.put(log);
            Navigator.pop(context);
          },
        ),
      )
    );
    onNeedResetDate?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .only(bottom: 10, left: 10, right: 10),
      padding: const .all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            clipBehavior: .antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: .circular(8),
            ),
            child: InkWell(
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (context) => WorkoutsScreen(
                    query: Boxes.workoutLogs.query(),
                    onDelete: (workout) {
                      final log = workout.asLog;
                      Boxes.workoutLogs.remove(log.id);
                    },
                  ),
                ),
              ),
              child: Padding(
                padding: const .all(5),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text("Workouts"),
                    IconButton(
                      onPressed: () => _startWorkout(context),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),

          WorkoutsWidget(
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
            onDelete: (workout) {
              final log = workout.asLog;
              Boxes.workoutLogs.remove(log.id);
            },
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
        ],
      ),
    );
  }
}
