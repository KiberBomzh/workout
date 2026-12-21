import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import './workouts_container.dart';
import 'package:workout/ui/workouts/screen.dart';
import 'package:workout/ui/workouts/widget.dart';
import 'package:workout/ui/workouts/planned/screen.dart';
import 'package:workout/ui/workouts/planned/widget.dart';
import 'package:workout/ui/workouts/constructor/screen.dart';

import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/plan_workout.dart';


class DayWorkouts extends StatelessWidget {
  final DateTime date;

  const DayWorkouts({
    super.key,
    required this.date,
  });

  String _formatDay() {
    final now = DateTime.now();
    if (now.year == date.year && now.month == date.month && now.day == date.day) {
      return "today";
    }

    final s = "${date.day}.${date.month}";
    if (now.year != date.year) {
      return "$s.${date.year}";
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final title = "Workouts ${_formatDay()}";

    return WorkoutsContainer(
      headTitle: title,
      headOnTap: () => Navigator.push(context,
        MaterialPageRoute(
          builder: (context) => _DayWorkoutsScreen(
            title: title,
            date: date,
          ),
        ),
      ),
      child: _DayWorkoutsWidget(date: date),
    );
  }
}

class _DayWorkoutsScreen extends StatelessWidget {
  final DateTime date;
  final String title;

  const _DayWorkoutsScreen({
    required this.date,
    this.title = "Workouts",
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: _DayWorkoutsWidget(date: date),
      ),
    );
  }
}

class _DayWorkoutsWidget extends StatelessWidget {
  final DateTime date;

  const _DayWorkoutsWidget({
    required this.date,
  });


  bool get _isToday {
    final now = DateTime.now();
    return now.year == date.year && now.month == date.month && now.day == date.day;
  }
  bool get _isBeforeToday {
    if (_isToday) return true;

    final now = DateTime.now();
    return date.isBefore(now);
  }
  bool get _isAfterToday {
    if (_isToday) return true;

    final now = DateTime.now();
    return date.isAfter(now);
  }

  void _startWorkout(BuildContext context) => Navigator.push(context,
    MaterialPageRoute(
      builder: (context) => WorkoutConstructorScreen(
        mode: .logConstructor,
      ),
    )
  );


  @override
  Widget build(BuildContext context) {
    return Material(
      type: .transparency,
      child: Column(
        children: [
          if (_isBeforeToday)
            Padding(
              padding: const .all(5),
              child: Column(
                spacing: 10,
                children: [
                  InkWell(
                    borderRadius: .circular(8),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => WorkoutsScreen(
                          title: "Logs",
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
                    child: Container(
                      width: double.infinity,
                      padding: const .all(5),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(
                          color: Theme.of(context).colorScheme.outline,
                          width: 2,
                        )),
                      ),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text("Logs", style: Theme.of(context).textTheme.titleSmall),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () => _startWorkout(context),
                          ),
                        ],
                      ),
                    ),
                  ),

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
                    onTap: (workout) => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => WorkoutConstructorScreen(
                          workout: workout,
                          mode: .logViewer,
                        ),
                      ),
                    ),
                    ifEmptyWidget: Center(
                      child: Text("There's no workout logs..."),
                    ),
                  ),
                ],
              ),
            ),

          if (_isAfterToday)
            Padding(
              padding: const .all(5),
              child: Column(
                spacing: 10,
                children: [
                  InkWell(
                    borderRadius: .circular(8),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => PlannedWorkoutsScreen(
                          query: Boxes.plannedWorkouts.query(),
                        ),
                      ),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const .all(5),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(
                          color: Theme.of(context).colorScheme.outline,
                          width: 2,
                        )),
                      ),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text("Planned", style: Theme.of(context).textTheme.titleSmall),
                          IconButton(
                            onPressed: () => planWorkout(
                              context: context,
                              date: date,
                            ),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  ),

                  PlannedWorkouts(
                    query: Boxes.plannedWorkouts.query(
                      PlannedWorkout_.date.lessOrEqualDate(date)
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

