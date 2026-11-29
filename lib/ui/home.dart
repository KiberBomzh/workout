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
          _buildWorkouts(),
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

  Widget _buildExercises() {
    return Container(
      margin: const .all(10),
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
    return Container(
      width: double.infinity,
      margin: const .all(10),
      padding: const .all(5),
      decoration: BoxDecoration(
        borderRadius: .circular(8),
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      child: Column(
        crossAxisAlignment: .start,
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
