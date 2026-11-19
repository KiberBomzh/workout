import 'package:material_ui/material_ui.dart';

import '../exercises/widget.dart';
import 'package:workout/data/exercise.dart';


class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final List<ExerciseLog> exercises = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Workot"),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => showModalBottomSheet(
              context: context,
              clipBehavior: .antiAlias,
              isScrollControlled: true,
              builder: (context) => Padding(
                padding: const .only(top: 20, bottom: 10, left: 5, right: 5),
                child: ExercisesWidget(
                  onPressed: (Exercise exercise) {
                    setState(() {
                      exercises.add(ExerciseLog.fromExercise(exercise));
                    });
                    Navigator.pop(context);
                  }
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];

                return Padding(
                  padding: const .symmetric(horizontal: 5, vertical: 2.5),
                  child: Material(
                    shape: RoundedRectangleBorder(
                      borderRadius: .circular(8),
                    ),
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: InkWell(
                      child: Padding(
                        padding: const .all(20),
                        child: Text(exercise.name),
                      ),
                      onTap: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
