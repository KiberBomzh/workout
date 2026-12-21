import 'package:material_ui/material_ui.dart';


class Calendar extends StatelessWidget {
  final int day;
  final int month;
  final int year;

  final Function(DateTime)? onTap;
  final Function(DateTime)? onLongTap;
  final Widget Function(DateTime, Color)? dayChild;

  const Calendar({
    super.key,
    required this.day,
    required this.month,
    required this.year,
    this.onTap,
    this.onLongTap,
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
        child: Padding(
          padding: const .all(1.5),
          child: Material(
            color: backgroundColor,
            child: InkWell(
              onTap: (onTap == null)
                ? null
                : () => onTap?.call(date),
              onLongPress: (onLongTap == null)
                ? null
                : () => onLongTap?.call(date),
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  const SizedBox(height: 15),

                  Text(date.day.toString(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: foregroundColor),
                  ),
                  SizedBox(  
                    height: 15,
                    child: dayChild?.call(date, foregroundColor)
                  ),
                ],
              ),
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
      // border: .all(),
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
