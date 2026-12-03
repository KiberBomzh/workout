import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import 'package:workout/data/workout.dart';

import './widget.dart';


class WorkoutsScreen extends StatelessWidget {
  final QueryBuilder<WorkoutLog> query;

  const WorkoutsScreen({
    super.key,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Workouts"),
      ),
      body: SafeArea(
        child: WorkoutsWidget(
          query: query,
          groupByMonth: true,
          ifEmptyWidget: Center(
            child: Text("There's nothing here..."),
          ),
        ),
      ),
    );
  }
}
