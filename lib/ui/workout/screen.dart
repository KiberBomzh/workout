import 'package:material_ui/material_ui.dart';

import '../exercises/widget.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';


final BorderRadius _defaultBorderRadius = .circular(8);


class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final List<ExerciseLog> exercises = []; // current exercise is [0]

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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (exercises.isEmpty) {
      return Center(
        child: Text("There's no exercises here. Add something"),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];

              if (index == 0) {
                return Column(
                  children: [
                    Container(
                      padding: const .symmetric(horizontal: 5),
                      width: double.infinity,
                      child: _buildExercise(exercise),
                    ),

                    Container(
                      padding: const .symmetric(horizontal: 15),
                      width: double.infinity,
                      child: _buildSets(exercise),
                    ),
                  ],
                );
              }

              return Padding(
                padding: const .symmetric(horizontal: 5, vertical: 2.5),
                child: _buildExercise(exercise),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExercise(ExerciseLog exercise) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: _defaultBorderRadius,
      ),
      child: InkWell(
        borderRadius: _defaultBorderRadius,
        child: Padding(
          padding: const .all(20),
          child: Text(exercise.name),
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildSets(ExerciseLog exercise) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: _defaultBorderRadius,
      ),
      child: Column(
        children: [
          ...exercise.sets.map<Widget>((SetLog setL) {
            return InkWell(
              borderRadius: _defaultBorderRadius,
              onTap: () {}, // TODO: edit
              child: Text("${setL.reps}"),
            );
          }),

          ElevatedButton(
            onPressed: () {}, // TODO: add new dialog
            child: Text("Add new"),
          ),
        ],
      ),
    );
  }
}
