import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import 'package:workout/data/workout.dart';

import './widget.dart';


class WorkoutsScreen extends StatelessWidget {
  final QueryBuilder<AbstractWorkout> query;
  final Function(AbstractWorkout) onTap;
  final Function(AbstractWorkout) onDelete;
  final String title;

  const WorkoutsScreen({
    super.key,
    required this.query,
    required this.onTap,
    required this.onDelete,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: WorkoutsWidget(
          query: query,
          onTap: onTap,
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
