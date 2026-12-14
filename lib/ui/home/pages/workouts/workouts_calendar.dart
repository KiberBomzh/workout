import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/calendar.dart';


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

  Stream<Map<DateTime, List<WorkoutLog>>> _watchWorkoutsPerDay(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0, 23, 59, 59);
    final queryBuilder = Boxes.workoutLogs.query(
      WorkoutLog_.date.betweenDate(firstDay, lastDay)
    );

    return queryBuilder.watch(triggerImmediately: true).map((query) {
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

          StreamBuilder<Map<DateTime, List<WorkoutLog>>>(
            key: ValueKey('${date.year}-${date.month}'),
            stream: _watchWorkoutsPerDay(date.year, date.month),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {};

              return Calendar(
                day: date.day,
                month: date.month,
                year: date.year,
                onTap: onDateChanged,
                dayChild: (date, foregroundColor) {
                  if (data[date] == null) {
                    return const SizedBox();
                  }
                  final workouts = data[date]!;
                  final icon = Icon(Icons.fitness_center_outlined,
                    color: foregroundColor,
                    size: 15,
                  );

                  if (workouts.length == 1) {
                    return Center(
                      child: icon,
                    );
                  } else {
                    return Row(
                      mainAxisAlignment: .center,
                      spacing: 5,
                      children: [
                        Text(workouts.length.toString(),
                          style: TextStyle(color: foregroundColor, fontSize: 12),
                        ),
                        icon,
                      ],
                    );
                  }
                },
              );
            },
          ),
        ]
      ),
    );
  }
}

