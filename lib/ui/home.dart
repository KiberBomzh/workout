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
          Column(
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
              Expanded(
                child: _buildWorkouts(),
              ),
            ],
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

          Expanded(
            child: WorkoutsWidget(
              query: Boxes.workouts.query(WorkoutLog_.date.betweenDate(
                DateTime.now().copyWith(
                  hour: 0,
                  minute: 0,
                  second: 0,
                ),
                DateTime.now().copyWith(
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
  int _getDaysInMonth(int month) {
    final maxDays = 31;
    final date = DateTime.now().toUtc().copyWith(day: 1, month: month);
    final nextMonth = date.add(Duration(days: maxDays));
    return maxDays - (nextMonth.day - 1);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final daysInMonth = _getDaysInMonth(now.month);
    final firstDay = now.copyWith(day: 1);
    final lastDay = now.copyWith(day: daysInMonth);
    final daysBefore = firstDay.weekday - 1;
    final daysAfter = 7 - lastDay.weekday;
    final daysInPrevMonth = _getDaysInMonth(firstDay.subtract(Duration(days: 1)).month);
    final daysTotal = daysBefore + daysInMonth + daysAfter;
    final weeks = (daysTotal / 7).toInt();

    return Table(
      children: List.generate(weeks, (weekIndex) {
        if (weekIndex == 0) {
          return TableRow(
            children: [
              ...List.generate(daysBefore, (index) {
                final day = daysInPrevMonth - (daysBefore - (index + 1));
                return _buildDay(day);
              }),

              ...List.generate(7 - daysBefore, (index) {
                final day = index + 1;
                return _buildDay(day);
              }),
            ],
          );

        } else if (weekIndex == (weeks - 1)) {
          return TableRow(
            children: [
              ...List.generate(7 - daysAfter, (index) {
                final day = daysInMonth - ( (7 - daysAfter) - (index + 1) );
                return _buildDay(day);
              }),

              ...List.generate(daysAfter, (index) {
                final day = index + 1;
                return _buildDay(day);
              }),
            ],
          );

        } else {
          return TableRow(
            children: List.generate(7, (dayIndex) {
              final day = (dayIndex + 1) + (7 * (weekIndex)) - daysBefore;
              return _buildDay(day);
            }).toList(),
          );
        }
      }),
    );
  }

  Widget _buildDay(int day) {
    return AspectRatio(
      aspectRatio: 1 / 1,
      child: Card(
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
}
