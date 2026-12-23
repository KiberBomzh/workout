import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import 'package:workout/objectbox.g.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/plan_workout.dart';
import 'package:workout/utils/calendar.dart';


typedef DayEntry = ({List<WorkoutLog> logs, List<PlannedWorkout> planned});

class WorkoutsCalendar extends StatelessWidget {
  final DateTime date;
  final Function(DateTime)? onDateChanged;
  final VoidCallback? onNeedResetDate;

  const WorkoutsCalendar({
    super.key,
    required this.date,
    this.onDateChanged,
    this.onNeedResetDate,
  });

  void _changeMonth(int newMonth) {
    final now = DateTime.now();
    DateTime newDate = date.copyWith(month: newMonth, day: 1);
    if (newDate.month == now.month && newDate.year == now.year) {
      newDate = newDate.copyWith(day: now.day);
    }
    onDateChanged?.call(newDate);
  }

  Stream<Map<DateTime, DayEntry>> _watchWorkoutsPerDay(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1);
    final daysBefore = firstDay.weekday - 1;
    final daysAfter = DateTime.daysPerWeek - lastDay.weekday;
    final start = DateTime(firstDay.year, firstDay.month, firstDay.day - daysBefore);
    final end = DateTime(lastDay.year, lastDay.month, lastDay.day + daysAfter, 0, 23, 59, 59);

    final logs = Boxes.workoutLogs.query(
      WorkoutLog_.date.betweenDate(start, end)
    ).watch(triggerImmediately: true).map((query) {
      final workouts = query.find();
      final Map<DateTime, List<WorkoutLog>> workoutsPerDay = {};
      for (final workout in workouts) {
        final day = DateTime(
          workout.date.year,
          workout.date.month,
          workout.date.day,
        );

        if (workoutsPerDay[day] != null) {
          workoutsPerDay[day]!.add(workout);
        } else {
          workoutsPerDay[day] = [workout];
        }
      }

      return workoutsPerDay;
    });

    final planned = Boxes.plannedWorkouts.query(
      PlannedWorkout_.date.betweenDate(start, end)
    ).watch(triggerImmediately: true).map((query) {
      final workouts = query.find();
      final Map<DateTime, List<PlannedWorkout>> workoutsPerDay = {};
      for (final workout in workouts) {
        final day = DateTime(
          workout.date.year,
          workout.date.month,
          workout.date.day,
        );

        if (workoutsPerDay[day] != null) {
          workoutsPerDay[day]!.add(workout);
        } else {
          workoutsPerDay[day] = [workout];
        }
      }

      return workoutsPerDay;
    });

    return Rx.combineLatest2(logs, planned, (l, p) {
      final Map<DateTime, DayEntry> result = {};
      for (final day in {...l.keys, ...p.keys}) {
        result[day] = (
          logs: l[day] ?? const [],
          planned: p[day] ?? const [],
        );
      }

      return result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: Column(
        children: [
          Material(
            type: .transparency,
            child: Row(
              children: [
                const SizedBox(width: 5),
                InkWell(
                  borderRadius: .circular(8),
                  onTap: (onDateChanged != null)
                    ? () => _changeMonth(date.month - 1)
                    : null,
                  child: Padding(
                    padding: const .all(10),
                    child: const Icon(Icons.chevron_left),
                  ),
                ),
                const SizedBox(width: 5),

                Expanded(
                  child: InkWell(
                    onLongPress: onNeedResetDate,
                    borderRadius: .circular(8),
                    child: Padding(
                      padding: const .all(5),
                      child: Center(
                        child: Text('${Calendar.monthToString(date.month)} ${date.year}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 5),
                InkWell(
                  borderRadius: .circular(8),
                  onTap: (onDateChanged != null)
                    ? () => _changeMonth(date.month + 1)
                    : null,
                  child: Padding(
                    padding: const .all(10),
                    child: const Icon(Icons.chevron_right),
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
          const SizedBox(height: 5),

          StreamBuilder<Map<DateTime, DayEntry>>(
            key: ValueKey('${date.year}-${date.month}'),
            stream: _watchWorkoutsPerDay(date.year, date.month),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {};

              return Calendar(
                day: date.day,
                month: date.month,
                year: date.year,
                onTap: onDateChanged,
                onLongTap: (date) => planWorkout(
                  context: context,
                  date: date,
                ),
                dayChild: (date, dayBackground) {
                  final entry = data[date];
                  if (entry == null || (entry.logs.isEmpty && entry.planned.isEmpty)) {
                    return const SizedBox();
                  }
                  final logs = entry.logs;
                  final planned = entry.planned;
                  final count = logs.length + planned.length;

                  final Color workoutColor;
                  if (count == 1) {
                    if (logs.isNotEmpty) {
                      workoutColor = logs.first.color;
                    } else {
                      workoutColor = planned.first.template.target!.color;
                    }
                  } else {
                    workoutColor = Theme.of(context).colorScheme.onSurface;
                  }

                  final Color foreground;
                  final Color background;
                  if (logs.length > planned.length) {
                    background = workoutColor;
                    foreground = dayBackground;
                  } else {
                    background = Colors.transparent;
                    foreground = workoutColor;
                  }
                  final icon = Icon(Icons.fitness_center_outlined,
                    color: foreground,
                    size: 12,
                  );
                  final text = Text(count.toString(),
                    style: TextStyle(color: foreground, fontSize: 10, fontWeight: .bold),
                  );

                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: background,
                      shape: .circle,
                    ),
                    child: Center(
                      child: (count == 1) ? icon : text,
                    ),
                  );
                },
              );
            },
          ),
        ]
      ),
    );
  }
}

