import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import './widget.dart';
import './timers.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/ask_before.dart';


const Duration defaultRest = Duration(minutes: 2);

class WorkoutConstructorScreen extends StatefulWidget {
  final AbstractWorkout? workout;
  final Function(WorkoutTemplate, Duration?)? onFinish;
  final bool showTimers;
  final bool showBottomBarButtons; // add exercise and done workout
  final bool showDuration;

  const WorkoutConstructorScreen({
    super.key,
    this.workout,
    this.onFinish,
    this.showTimers = true,
    this.showBottomBarButtons = true,
    this.showDuration = false,
  }) : 
    assert( !(showTimers && showDuration) ),
    assert( !(showDuration && workout == null) );

  @override
  State<WorkoutConstructorScreen> createState() => _WorkoutConstructorScreenState();
}

class _WorkoutConstructorScreenState extends State<WorkoutConstructorScreen> {
  final GlobalKey<TimersWidgetState> _timersKey = GlobalKey();
  final GlobalKey<WorkoutConstructorState> _workoutKey = GlobalKey();

  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: (_canPop || widget.workout != null),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        askBefore(
          context: context,
          action: () {
            setState(() => _canPop = true);
            Navigator.pop(context);
          }
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Workout"),
        ),
        body: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        Expanded(
          child: WorkoutConstructor(
            key: _workoutKey,
            workout: widget.workout,
            onAddNewSet: (rest) {
              _timersKey.currentState?.addNewSet(rest);
            },
            onFinishExerciseHook: (isThereUnfinished) {
              _timersKey.currentState?.finishExercise(isThereUnfinished);
              _timersKey.currentState?.setCurrentExercise(isThereUnfinished);
            },
          ),
        ),

        if (widget.showTimers || widget.showBottomBarButtons || (widget.showDuration && widget.workout != null) )
          _buildBottomBar(),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const .all(10),
      decoration: BoxDecoration(
        borderRadius: const .vertical(top: .circular(20)),
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      child: Row(
        children: [
          if (widget.showTimers)
            TimersWidget(
              key: _timersKey,
              defaultRest: defaultRest,
              isThereCurrentExercise: false,
            ),
          if (widget.showDuration)
            Container(
              padding: const .all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: .circular(8),
              ),
              child: Text("Total duration: ${widget.workout!.durationStr}"),
            ),
          const Spacer(),

          if (widget.showBottomBarButtons) ...[
            IconButton(
              icon: const Icon(Icons.done),
              onPressed: () => askBefore(
                context: context,
                action: () {
                  final elapsed = _timersKey.currentState?.getTotalElapsed();
                  final workout = _workoutKey.currentState?.finish();
                  if (workout == null) return;

                  widget.onFinish?.call(workout, elapsed);
                },
              ),
            ),

            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _workoutKey.currentState?.addNewExercise(() {
                _timersKey.currentState?.startExerciseStopwatch();
                _timersKey.currentState?.setCurrentExercise(true);
              }),
            ),
          ],
        ],
      ),
    );
  }
}
