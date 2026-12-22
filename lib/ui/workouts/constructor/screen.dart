import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/ask_before.dart';
import 'package:workout/utils/color_picker.dart';

import './log_constructor.dart';
import './log_viewer.dart';
import './template_constructor.dart';


const Duration defaultRest = Duration(minutes: 2);

enum WorkoutConstructorMode {
  logConstructor,
  logViewer,
  templateConstructor
}

class WorkoutConstructorScreen extends StatefulWidget {
  final AbstractWorkout? workout;
  final WorkoutConstructorMode mode;
  final void Function(WorkoutConstructorMode)? onFinish;

  const WorkoutConstructorScreen({
    super.key,
    this.workout,
    required this.mode,
    this.onFinish,
  });


  @override
  State<WorkoutConstructorScreen> createState() => _WorkoutConstructorScreenState();
}

class _WorkoutConstructorScreenState extends State<WorkoutConstructorScreen> {
  late bool _canPop = widget.mode == .logViewer;
  late WorkoutConstructorMode _currentMode = widget.mode;
  bool get _canModify => _currentMode != .logViewer;

  late final TextEditingController _workoutNameController;
  late Color _workoutColor = widget.workout?.color ?? Color(defaultWorkoutColor);
  WorkoutTemplate? _workout;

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

  String _getCurrentWorkoutName() => _workoutNameController.text;
  Color _getCurrentWorkoutColor() => _workoutColor;

  void _startWorkout(WorkoutTemplate workout) {
    setState(() {
      _workout = workout;
      _currentMode = .logConstructor;
      _canPop = false;
    });
  }

  void _onFinish() => widget.onFinish?.call(_currentMode);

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
            enabled: _canModify,
            decoration: InputDecoration(
              border: InputBorder.none,
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _workoutColor,
                disabledBackgroundColor: _workoutColor,
                shape: CircleBorder(),
              ),
              onPressed: _canModify ? () async {
                final result = await ColorPickerDialog.show(
                  context: context,
                  initialColor: _workoutColor,
                );
                if (result == null) return;

                setState(() => _workoutColor = result);
              } : null,
              child: const SizedBox(),
            ),
          ],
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
          child: switch (_currentMode) {
            .logConstructor => WorkoutLogConstructor(
              workout: _workout ?? WorkoutTemplate(),
              getCurrentWorkoutName: _getCurrentWorkoutName,
              getCurrentWorkoutColor: _getCurrentWorkoutColor,
              onFinish: _onFinish,
            ),
            .logViewer => WorkoutLogViewer(
              workout: widget.workout!.asLog,
              onStartWorkout: _startWorkout,
            ),
            .templateConstructor => WorkoutTemplateConstructor(
              workout: widget.workout?.asTemplate,
              onStartWorkout: _startWorkout,
              getCurrentWorkoutName: _getCurrentWorkoutName,
              getCurrentWorkoutColor: _getCurrentWorkoutColor,
              onFinish: _onFinish,
            ),
          },
        ),

      ],
    );
  }
}

