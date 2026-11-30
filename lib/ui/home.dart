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
              Expanded(
                flex: 3,
                child: _buildInContainer(
                  child: WorkoutsCalendar(),
                ),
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

  int _getMaxWeeksInMonth(int month) {
    final firstDay = 1;
    final lastDay = _getDaysInMonth(month);
    final firstDayDate = DateTime.now().copyWith(day: firstDay);
    final firstWeekDay = firstDayDate.weekday;
    final lastWeekDay = ((lastDay - 1) % 7) + firstWeekDay;
    
    final s = firstDay + (7 - firstWeekDay);
    final e = lastDay - lastWeekDay;
    final int weeks = (((lastDay - s - e) / 7) as int) + 2;
    return weeks;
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

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
      ),
      children: [
        ...List<Widget>.generate(daysBefore, (index) {
          final day = daysInPrevMonth - (daysBefore - (index + 1));
          return _buildDay(day);
        }),

        ...List<Widget>.generate(daysInMonth, (index) {
          final day = index + 1;
          return _buildDay(day);
        }),

        ...List<Widget>.generate(daysAfter, (index) {
          final day = index + 1;
          return _buildDay(day);
        }),
      ],
    );
  }

  Widget _buildDay(int day) {
    return Card(
      child: Center(
        child: Text(day.toString()),
      ),
    );
  }
}
