import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class WorkoutsCalendar extends StatelessWidget {
  final DateTime date;
  final Function(DateTime)? onDateChanged;

  const WorkoutsCalendar({
    super.key,
    required this.date,
    this.onDateChanged,
  });

  void _changeMonth(int newMonth) {
    final newDate = date.copyWith(month: newMonth, day: 1);
    onDateChanged?.call(newDate);
  }

  Stream<Map<DateTime, List<WorkoutLog>>> _watchWorkoutsPerDay(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0, 23, 59, 59);
    final queryBuilder = Boxes.workouts.query(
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
      margin: const .only(top: 10, left: 10, right: 10),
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
                    child: Icon(Icons.chevron_left),
                  ),
                ),
                const Spacer(),

                Text('${Calendar.monthToString(date.month)} ${date.year}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                const Spacer(),
                InkWell(
                  borderRadius: .circular(8),
                  onTap: (onDateChanged != null)
                    ? () => _changeMonth(date.month + 1)
                    : null,
                  child: Padding(
                    padding: const .all(10),
                    child: Icon(Icons.chevron_right),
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
                  final double iconSize = 18;
                  final icon = Icon(Icons.fitness_center_outlined,
                    color: foregroundColor,
                    size: iconSize,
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
                          style: TextStyle(color: foregroundColor),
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

class Calendar extends StatelessWidget {
  final int day;
  final int month;
  final int year;

  final Function(DateTime)? onTap;
  final Widget Function(DateTime, Color)? dayChild;

  const Calendar({
    super.key,
    required this.day,
    required this.month,
    required this.year,
    this.onTap,
    this.dayChild,
  });


  int _getDaysInMonth(int year, int month) =>
    DateTime(year, month + 1, 0).day;

  static String dayToString(int day) => switch (day) {
    DateTime.monday => 'Mon',
    DateTime.tuesday => 'Tue',
    DateTime.wednesday => 'Wed',
    DateTime.thursday => 'Thu',
    DateTime.friday => 'Fri',
    DateTime.saturday => 'Sat',
    DateTime.sunday => 'Sun',

    _ => 'N/D',
  };

  static String monthToString(int month) => switch (month) {
    DateTime.january => 'January',
    DateTime.february => 'February',
    DateTime.march => 'March',
    DateTime.april => 'April',
    DateTime.may => 'May',
    DateTime.june => 'June',
    DateTime.july => 'July',
    DateTime.august => 'August',
    DateTime.september => 'September',
    DateTime.october => 'October',
    DateTime.november => 'November',
    DateTime.december => 'December',

    _ => 'N/D',
  };

  @override
  Widget build(BuildContext context) {
    Widget buildDay(DateTime date) {
      final colorScheme = Theme.of(context).colorScheme;

      final Color backgroundColor;
      final Color foregroundColor;
      if (date.month != month) {
        backgroundColor = colorScheme.surfaceContainerLow;
        foregroundColor = colorScheme.onSurface;
      } else if (date == DateTime(year, month, day)) {
        backgroundColor = colorScheme.primary;
        foregroundColor = colorScheme.onPrimary;
      } else {
        backgroundColor = colorScheme.surfaceContainerHigh;
        foregroundColor = colorScheme.onSurface;
      }

      return AspectRatio(
        aspectRatio: 3 / 4,
        child: Card(
          elevation: 0,
          margin: const .all(2.5),
          color: backgroundColor,
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: (onTap == null)
              ? null
              : () => onTap?.call(date),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                Text(date.day.toString(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: foregroundColor),
                ),
                if (dayChild != null)
                  dayChild!.call(date, foregroundColor),
              ],
            ),
          ),
        ),
      );
    }

    final daysInMonth = _getDaysInMonth(year, month);
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month, daysInMonth);
    final daysBefore = firstDay.weekday - 1;
    final daysAfter = DateTime.daysPerWeek - lastDay.weekday;

    final monthBefore = firstDay.subtract(Duration(days: 1));
    final monthAfter = lastDay.add(Duration(days: 1));
    final daysInPrevMonth = _getDaysInMonth(year, monthBefore.month);

    final daysTotal = daysBefore + daysInMonth + daysAfter;
    final weeks = daysTotal ~/ DateTime.daysPerWeek;

    return Table(
      children: List.generate(weeks + 1, (weekIndex) {
        final List<Widget> children;
        if (weekIndex == 0) {
          children = List.generate(DateTime.daysPerWeek, (index) {
            final dayIndex = index + 1;
            final dayText = dayToString(dayIndex);

            return Center(
              child: Text(dayText),
            );
          });
        } else if (weekIndex == 1) {
          children = [
            ...List.generate(daysBefore, (index) {
              final day = daysInPrevMonth - (daysBefore - (index + 1));
              return buildDay(monthBefore.copyWith(day: day));
            }),

            ...List.generate(DateTime.daysPerWeek - daysBefore, (index) {
              final day = index + 1;
              // ignore: unnecessary_this
              return buildDay(DateTime(this.year, this.month, day));
            }),
          ];

        } else if (weekIndex == weeks) {
          children = [
            ...List.generate(DateTime.daysPerWeek - daysAfter, (index) {
              final day = daysInMonth - ( (DateTime.daysPerWeek - daysAfter) - (index + 1) );
              // ignore: unnecessary_this
              return buildDay(DateTime(this.year, this.month, day));
            }),

            ...List.generate(daysAfter, (index) {
              final day = index + 1;
              return buildDay(monthAfter.copyWith(day: day));
            }),
          ];

        } else {
          children = List.generate(DateTime.daysPerWeek, (dayIndex) {
            final day = (dayIndex + 1) + (DateTime.daysPerWeek * (weekIndex - 1)) - daysBefore;
            // ignore: unnecessary_this
            return buildDay(DateTime(this.year, this.month, day));
          });
        }

        return TableRow(children: children);
      }),
    );
  }
}
