import 'package:material_ui/material_ui.dart';

import './widget.dart';
import './timers.dart';


const Duration defaultRest = Duration(minutes: 2);

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final GlobalKey<TimersWidgetState> _timersKey = GlobalKey();
  final GlobalKey<WorkoutWidgetState> _workoutKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Workout"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: WorkoutWidget(
                key: _workoutKey,
                onAddNewSet: (rest) {
                  _timersKey.currentState?.addNewSet(rest);
                },
                onFinishExerciseHook: (isThereUnfinished) {
                  _timersKey.currentState?.finishExercise(isThereUnfinished);
                  _timersKey.currentState?.setCurrentExercise(isThereUnfinished);
                },
              ),
            ),

            Container(
              padding: const .all(10),
              decoration: BoxDecoration(
                borderRadius: const .vertical(top: .circular(20)),
                color: Theme.of(context).colorScheme.surfaceContainer,
              ),
              child: Row(
                children: [
                  TimersWidget(
                    key: _timersKey,
                    defaultRest: defaultRest,
                    isThereCurrentExercise: false,
                  ),
                  const Spacer(),

                  IconButton(
                    icon: const Icon(Icons.done),
                    onPressed: () {
                      final elapsed = _timersKey.currentState?.getTotalElapsed();
                      if (elapsed != null) {
                        _workoutKey.currentState?.finish(elapsed);
                        Navigator.pop(context);
                      }
                    },
                  ),

                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _workoutKey.currentState?.addNewExercise(() {
                      _timersKey.currentState?.startExerciseStopwatch();
                      _timersKey.currentState?.setCurrentExercise(true);
                    }),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
