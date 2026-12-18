import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/utils/ask_before.dart';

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

  const WorkoutConstructorScreen({
    super.key,
    this.workout,
    required this.mode,
  });


  @override
  State<WorkoutConstructorScreen> createState() => _WorkoutConstructorScreenState();
}

class _WorkoutConstructorScreenState extends State<WorkoutConstructorScreen> {
  late bool _canPop = widget.mode == .logViewer;
  late WorkoutConstructorMode _currentMode = widget.mode;

  late final TextEditingController _workoutNameController;
  final _templateConstructorKey = GlobalKey<WorkoutTemplateConstructorState>();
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

  void _startWorkout() {
    setState(() {
      _workout = switch (_currentMode) {
        .logConstructor => null,
        .logViewer => widget.workout?.asTemplate,
        .templateConstructor => _templateConstructorKey.currentState?.finish(),
      };
      _currentMode = .logConstructor;
      _canPop = false;
    });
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
            enabled: _currentMode != .logViewer,
            decoration: InputDecoration(
              border: InputBorder.none,
            ),
          ),
        ),
        body: SafeArea(
          child: _buildBody(),
        ),
        floatingActionButton: (_currentMode != .logConstructor) ? Padding(
          padding: const .only(bottom: 60),
          child: FloatingActionButton(
            onPressed: _startWorkout,
            child: Text("Start"),
          )
        ) : null,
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
            ),
            .logViewer => WorkoutLogViewer(
              workout: widget.workout!.asLog,
            ),
            .templateConstructor => WorkoutTemplateConstructor(
              key: _templateConstructorKey,
              workout: widget.workout?.asTemplate,
              getCurrentWorkoutName: _getCurrentWorkoutName,
            ),
          },
        ),

      ],
    );
  }
}

