import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import 'package:workout/data/workout.dart';

import './widget.dart';


class WorkoutsScreen extends StatelessWidget {
  final QueryBuilder<AbstractWorkout> query;
  final Function(AbstractWorkout) onDelete;

  const WorkoutsScreen({
    super.key,
    required this.query,
    required this.onDelete,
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
          onDelete: onDelete,
          groupByMonth: true,
          ifEmptyWidget: Center(
            child: Text("There's nothing here..."),
          ),
        ),
      ),
    );
  }
}
