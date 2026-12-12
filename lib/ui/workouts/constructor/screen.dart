import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import './widget.dart';
import './timers.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/ask_before.dart';
import 'package:workout/utils/wait_for_state.dart';


const Duration defaultRest = Duration(minutes: 2);

class WorkoutConstructorScreen extends StatefulWidget {
  final AbstractWorkout? workout;
  final Function(WorkoutTemplate, Duration?)? onFinish;
  final bool template;
  final bool showTimers;
  final bool showBottomBarButtons; // add exercise and done workout
  final bool showDuration;

  const WorkoutConstructorScreen({
    super.key,
    this.workout,
    this.onFinish,
    this.template = false,
    this.showTimers = true,
    this.showBottomBarButtons = true,
    this.showDuration = false,
  }) : 
    assert( !(showTimers && showDuration) ),
    assert( !(showDuration && workout == null) );

  static WorkoutConstructorScreen logViewer(AbstractWorkout workout, {
    Function(WorkoutTemplate, Duration?)? onFinish,
  }) => WorkoutConstructorScreen(
    workout: workout,
    showDuration: true,
    showTimers: false,
    showBottomBarButtons: false,
    onFinish: onFinish,
  );
  static WorkoutConstructorScreen templateViewer(AbstractWorkout workout,{
    Function(WorkoutTemplate, Duration?)? onFinish,
  }) => WorkoutConstructorScreen(
    workout: workout,
    template: true,
    showTimers: false,
    onFinish: onFinish,
  );

  @override
  State<WorkoutConstructorScreen> createState() => _WorkoutConstructorScreenState();
}

class _WorkoutConstructorScreenState extends State<WorkoutConstructorScreen> {
  final GlobalKey<TimersWidgetState> _timersKey = GlobalKey();
  final GlobalKey<WorkoutConstructorState> _workoutKey = GlobalKey();

  late bool _showTimers = widget.showTimers;
  late bool _showBottomBarButtons = widget.showBottomBarButtons;
  late bool _showDuration = widget.showDuration;

  late bool _showStartWorkout = widget.workout != null;

  late final TextEditingController _workoutNameController;


  late bool _canPop = widget.workout != null;

  @override
  void initState() {
    super.initState();
    _workoutNameController = TextEditingController(text: widget.workout?.name ?? defaultWorkoutName);
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _workoutNameController.dispose();
    super.dispose();
  }

  void _startWorkout() { // from widget.workout
    setState(() {
      _showTimers = true;
      _showBottomBarButtons = true;
      _showDuration = false;

      _showStartWorkout = false;
      _canPop = false;
    });
    waitForState(_timersKey, _workoutKey.currentState?.startWorkout);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canPop,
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
          title: TextField(
            controller: _workoutNameController,
            enabled: _showBottomBarButtons,
            decoration: InputDecoration(
              border: InputBorder.none,
            ),
          ),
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
            template: widget.template,
            onAddNewSet: (rest) {
              _timersKey.currentState?.addNewSet(rest);
            },
            onFinishExerciseHook: (isThereUnfinished) {
              _timersKey.currentState?.finishExercise(isThereUnfinished);
              _timersKey.currentState?.setCurrentExercise(isThereUnfinished);
            },
            onSetCurrentExercise: () {
              _timersKey.currentState?.startExerciseStopwatch();
              _timersKey.currentState?.setCurrentExercise(true);
            },
          ),
        ),

        if (_showTimers || _showBottomBarButtons || (_showDuration && widget.workout != null) )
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
          if (_showTimers)
            TimersWidget(
              key: _timersKey,
              defaultRest: defaultRest,
              isThereCurrentExercise: false,
            )
          else if (_showDuration)
            Container(
              padding: const .all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: .circular(8),
              ),
              child: Text("Total duration: ${widget.workout!.durationStr}"),
            ),
          if (_showTimers || _showDuration)
            const Spacer(),

          if (_showStartWorkout)
            ElevatedButton(
              onPressed: _startWorkout,
              child: Text("Start workout"),
            ),

          if (_showBottomBarButtons) ...[
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.done),
              onPressed: () => askBefore(
                context: context,
                action: () {
                  final elapsed = _timersKey.currentState?.getTotalElapsed();
                  final workout = _workoutKey.currentState?.finish(_workoutNameController.text);
                  if (workout == null) return;

                  widget.onFinish?.call(workout, elapsed);
                  Navigator.pop(context);
                },
              ),
            ),

            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _workoutKey.currentState?.addNewExercise(),
            ),
          ],
        ],
      ),
    );
  }
}
