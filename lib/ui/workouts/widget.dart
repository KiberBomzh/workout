import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import './constructor/screen.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/ask_before.dart';
import 'package:workout/utils/calendar.dart';


class WorkoutsWidget extends StatelessWidget {
  final QueryBuilder<AbstractWorkout> query;
  final Function(AbstractWorkout) onDelete;
  final Widget ifEmptyWidget;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final bool groupByMonth;

  const WorkoutsWidget({
    super.key,
    required this.query,
    required this.onDelete,
    required this.ifEmptyWidget,
    this.shrinkWrap = false,
    this.physics,
    this.groupByMonth = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AbstractWorkout>>(
      stream: query
        .order(WorkoutLog_.date)
        .watch(triggerImmediately: true)
        .map((query) => query.find()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final workouts = snapshot.data!;

        if (workouts.isEmpty) {
          return ifEmptyWidget;
        }

        if (groupByMonth && workouts.first.date != null) {
          final now = DateTime.now();
          final Map<DateTime, List<AbstractWorkout>> groupedWorkouts = {};
          for (final workout in workouts) {
            DateTime date = DateTime(
              workout.date!.year, 
              workout.date!.month,
            );

            if (groupedWorkouts[date] != null) {
              groupedWorkouts[date]!.add(workout);
            } else {
              groupedWorkouts[date] = [workout];
            }
          }

          return ListView(
            shrinkWrap: shrinkWrap,
            physics: physics,
            padding: const .all(5),
            children: [
              ...groupedWorkouts.entries.map((entry) {
                final date = entry.key;
                final workouts = entry.value;

                return ExpansionTile(
                  title: Text(Calendar.monthToString(date.month)),
                  subtitle: Text('${date.year}'),
                  initiallyExpanded: (now.year == date.year && now.month == date.month),
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: .circular(8),
                  ),
                  collapsedBackgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                  collapsedShape: RoundedRectangleBorder(
                    borderRadius: .circular(8),
                  ),
                  children: [
                    ...workouts.map((workout) {
                      return WorkoutItem(workout,
                        onDelete: onDelete,
                      );
                    }),
                  ],
                );
              }),
            ],
          );
        }

        return ListView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: workouts.length,
          itemBuilder: (context, index) {
            final workout = workouts[index];
            return WorkoutItem(workout,
              onDelete: onDelete
            );
          },
        );
      },
    );
  }
}

class WorkoutItem extends StatelessWidget {
  final AbstractWorkout workout;
  final Function(AbstractWorkout) onDelete;

  const WorkoutItem(this.workout, {
    super.key,
    required this.onDelete,
  });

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .all(5),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        clipBehavior: .antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(8),
        ),
        child: InkWell(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(
              builder: (context) => WorkoutConstructorScreen(
                workout: workout,
                showDuration: true,
                showTimers: false,
                showBottomBarButtons: false,
              ),
            ),
          ),
          child: Padding(
            padding: const .all(5),
            child: Row(
              children: [
                Text(workout.name),

                const Spacer(),

                if (workout.date != null)
                  Text(_formatDate(workout.date!)),

                const SizedBox(width: 1),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => askBefore(
                    context: context,
                    action: () => onDelete(workout),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
