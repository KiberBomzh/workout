import 'package:material_ui/material_ui.dart';
import 'package:workout/objectbox.g.dart';

import 'package:workout/data/workout.dart';
import './widget.dart';


class PlannedWorkoutsScreen extends StatelessWidget {
  final QueryBuilder<PlannedWorkout> query;
  
  const PlannedWorkoutsScreen({
    super.key,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Planned workouts"),
        // TODO: add button to plan new workouts
      ),
      body: SafeArea(
        child: Padding(
          padding: const .all(5),
          child: PlannedWorkouts(query: query),
        ),
      ),
    );
  }
}
