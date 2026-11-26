import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import './exercises/widget.dart';
import './exercises/constructor/screen.dart';
import './workout/screen.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';


class Home extends StatefulWidget {
  const Home({
    super.key,
  });

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  String _getWithZeroBehind(int number) {
    if (number > 9) {
      return number.toString();
    } else {
      return '0$number';
    }
  }

  String _formatDate(DateTime date) {
    final day = _getWithZeroBehind(date.day);
    final month = _getWithZeroBehind(date.month);
    final hour = _getWithZeroBehind(date.hour);
    final minute = _getWithZeroBehind(date.minute);
    return '$day.$month $hour:$minute';
  }

  void _startWorkout() => Navigator.push(context,
    MaterialPageRoute(
      builder: (context) => const WorkoutScreen(),
    )
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: _buildExercises(),
            ),

            Expanded(
              flex: 2,
              child: _buildWorkouts(),
            ),
          ],
        ),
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
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("Exercises"),
              IconButton(
                icon: Icon(Icons.add),
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (context) => const ExerciseConstructorScreen(),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: ExercisesWidget(),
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
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text("Workouts today"),
              IconButton(
                onPressed: _startWorkout,
                icon: Icon(Icons.add),
              ),
            ],
          ),

          Expanded(
            child: StreamBuilder<List<WorkoutLog>>(
              stream: Boxes.workouts.query(WorkoutLog_.date.betweenDate(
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
              )).watch(triggerImmediately: true)
                .map((query) => query.find()),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final workouts = snapshot.data!;

                if (workouts.isEmpty) {
                  return Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      ),
                      onPressed: _startWorkout,
                      child: Text("Start workout"),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: workouts.length,
                  itemBuilder: (context, index) {
                    final workout = workouts[index];

                    return Padding(
                      padding: const .all(5),
                      child: Material(
                        color: Theme.of(context).colorScheme.surfaceContainerHigh,
                        clipBehavior: .antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(8),
                        ),
                        child: InkWell(
                          onTap: () {}, // TODO: open workout
                          child: Padding(
                            padding: const .all(5),
                            child: Row(
                              children: [
                                Text(workout.name),

                                const Spacer(),

                                Text(_formatDate(workout.date)),

                                const SizedBox(width: 1),
                                IconButton(
                                  icon: Icon(Icons.delete),
                                  onPressed: () => Boxes.workouts.remove(workout.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
