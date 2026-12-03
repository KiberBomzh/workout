import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import './constructor/screen.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/ask_before.dart';


class WorkoutsWidget extends StatelessWidget {
  final QueryBuilder<WorkoutLog> query;
  final Widget ifEmptyWidget;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const WorkoutsWidget({
    super.key,
    required this.query,
    required this.ifEmptyWidget,
    this.shrinkWrap = false,
    this.physics,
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
    return StreamBuilder<List<WorkoutLog>>(
      stream: query.watch(triggerImmediately: true)
        .map((query) => query.find()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final workouts = snapshot.data!;

        if (workouts.isEmpty) {
          return ifEmptyWidget;
        }

        return ListView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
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

                        Text(_formatDate(workout.date)),

                        const SizedBox(width: 1),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => askBefore(
                            context: context,
                            action: () => Boxes.workouts.remove(workout.id)
                          ),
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
    );
  }
}
