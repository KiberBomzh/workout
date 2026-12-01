import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import './exercises/widget.dart';
import './exercises/screen.dart';
import './exercises/constructor/screen.dart';
import './workouts/widget.dart';
import './workouts/screen.dart';
import './workout/screen.dart';
import 'package:workout/utils/services/store.dart';


class Home extends StatefulWidget {
  const Home({
    super.key,
  });

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int _currentPageIndex = 1;

  void _startWorkout() => Navigator.push(context,
    MaterialPageRoute(
      builder: (context) => const WorkoutScreen(),
    )
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: [
        _buildExercises(),
        SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const .only(top: 10, left: 10, right: 10),
                padding: const .all(5),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: .circular(8),
                ),
                child: WorkoutsCalendar(),
              ),
              _buildWorkouts(),
            ],
          ),
        ),
        _buildSettings(),
        ][_currentPageIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentPageIndex,
        onDestinationSelected: (index) => setState(() => _currentPageIndex = index),
        destinations: [
          NavigationDestination(
            label: "Exercises",
            icon: Icon(Icons.book),
          ),
          NavigationDestination(
            label: "Workouts",
            icon: Icon(Icons.fitness_center),
          ),
          NavigationDestination(
            label: "Settings",
            icon: Icon(Icons.settings),
          ),
        ],
      ),
    );
  }

  Widget _buildInContainer({required Widget child}) {
    return Container(
      margin: const .all(10),
      padding: const .all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: child,
    );
  }

  Widget _buildExercises() {
    return _buildInContainer(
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
                  builder: (context) => ExercisesScreen(
                    onPressed: (exercise) => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => ExerciseConstructorScreen(exercise: exercise),
                      ),
                    ),
                  ),
                ),
              ),
              child: Padding(
                padding: const .all(5),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text("Exercises"),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(
                          builder: (context) => const ExerciseConstructorScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ExercisesWidget(
              onPressed: (exercise) => Navigator.push(context,
                MaterialPageRoute(
                  builder: (context) => ExerciseConstructorScreen(exercise: exercise),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkouts() {
    final now = DateTime.now();

    return _buildInContainer(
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
                    query: Boxes.workouts.query(),
                  ),
                ),
              ),
              child: Padding(
                padding: const .all(5),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text("Workouts today"),
                    IconButton(
                      onPressed: _startWorkout,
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
            query: Boxes.workouts.query(WorkoutLog_.date.betweenDate(
              now.copyWith(
                hour: 0,
                minute: 0,
                second: 0,
              ),
              now.copyWith(
                hour: 23,
                minute: 59,
                second: 59,
              ),
            )),
            ifEmptyWidget: Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                ),
                onPressed: _startWorkout,
                child: Text("Start workout"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    return Center(
      child: Text("Хуй там! Потом сделаю"),
    );
  }
}

class WorkoutsCalendar extends StatefulWidget {
  const WorkoutsCalendar({super.key});

  @override
  State<WorkoutsCalendar> createState() => _WorkoutsCalendarState();
}

class _WorkoutsCalendarState extends State<WorkoutsCalendar> {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Calendar(
      day: now.day,
      month: now.month,
      year: now.year,
    );
  }
}

class Calendar extends StatelessWidget {
  final int day;
  final int month;
  final int year;

  const Calendar({
    super.key,
    required this.day,
    required this.month,
    required this.year,
  });


  int _getDaysInMonth(int year, int month) =>
    DateTime(year, month + 1, 0).day;

  @override
  Widget build(BuildContext context) {
    Widget buildDay(int day, {isInCurrentMonth = true}) {
      final colorScheme = Theme.of(context).colorScheme;

      return AspectRatio(
        aspectRatio: 1 / 1,
        child: Card(
          color: (isInCurrentMonth)
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerLow,
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: () {},
            child: Center(
              child: Text(day.toString()),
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
    final daysInPrevMonth = _getDaysInMonth(year, firstDay.subtract(Duration(days: 1)).month);
    final daysTotal = daysBefore + daysInMonth + daysAfter;
    final weeks = daysTotal ~/ DateTime.daysPerWeek;

    return Table(
      children: List.generate(weeks + 1, (weekIndex) {
        final List<Widget> children;
        if (weekIndex == 0) {
          children = List.generate(DateTime.daysPerWeek, (index) {
            final dayIndex = index + 1;
            final dayText = switch (dayIndex) {
              DateTime.monday => 'Mon',
              DateTime.tuesday => 'Tue',
              DateTime.wednesday => 'Wed',
              DateTime.thursday => 'Thu',
              DateTime.friday => 'Fri',
              DateTime.saturday => 'Sat',
              DateTime.sunday => 'Sun',

              _ => 'N/D',
            };

            return Center(
              child: Text(dayText),
            );
          });
        } else if (weekIndex == 1) {
          children = [
            ...List.generate(daysBefore, (index) {
              final day = daysInPrevMonth - (daysBefore - (index + 1));
              return buildDay(day, isInCurrentMonth: false);
            }),

            ...List.generate(DateTime.daysPerWeek - daysBefore, (index) {
              final day = index + 1;
              return buildDay(day);
            }),
          ];

        } else if (weekIndex == weeks) {
          children = [
            ...List.generate(DateTime.daysPerWeek - daysAfter, (index) {
              final day = daysInMonth - ( (DateTime.daysPerWeek - daysAfter) - (index + 1) );
              return buildDay(day);
            }),

            ...List.generate(daysAfter, (index) {
              final day = index + 1;
              return buildDay(day, isInCurrentMonth: false);
            }),
          ];

        } else {
          children = List.generate(DateTime.daysPerWeek, (dayIndex) {
            final day = (dayIndex + 1) + (DateTime.daysPerWeek * (weekIndex - 1)) - daysBefore;
            return buildDay(day);
          });
        }

        return TableRow(children: children);
      }),
    );

  }

}
