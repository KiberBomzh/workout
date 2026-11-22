import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../exercises/widget.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';


const String _defaultDisplayTime = '0:00:00';
const String _defaultRestDisplayTime = '00:00';
const Duration _defaultRest = Duration(minutes: 2);

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final List<ExerciseLog> _exercises = [];
  final List<ExerciseLog> _finishedExercises = [];
  ExerciseLog? _currentExercise;


  late final Timer? _ticker;

  final Stopwatch _totalStopwatch = Stopwatch();
  String _totalTimeDisplay = _defaultDisplayTime;

  final Stopwatch _exerciseStopwatch = Stopwatch();
  String _exerciseTimeDisplay = _defaultDisplayTime;

  Timer? _restTimer;
  DateTime? _restStart;
  Duration _currentRest = _defaultRest;
  String _restTimeDisplay = _defaultRestDisplayTime;


  @override
  void initState() {
    super.initState();
    _totalStopwatch.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _totalTimeDisplay = _getElapsedStr(_totalStopwatch.elapsed);

          if (_currentExercise != null) {
            _exerciseTimeDisplay = _getElapsedStr(_exerciseStopwatch.elapsed);
          } else {
            _exerciseTimeDisplay = _defaultDisplayTime;
          }

          if (_restStart != null) {
            final now = DateTime.now();
            final difference = now.difference(_restStart!);
            final residue = _currentRest - difference;
            _restTimeDisplay = _getResidueStr(residue);
          }
        }); // update ui for stopwatch
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _getElapsedStr(Duration elapsed) {
    final String s = elapsed.toString();
    final int index = s.indexOf('.');
    return s.substring(0, index);
  }

  String _getResidueStr(Duration residue) {
    final s = _getElapsedStr(residue);
    final index = s.indexOf(':');
    return s.substring(index + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Workout"),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildBody(),
          ),

          Container(
            padding: const .all(10),
            decoration: BoxDecoration(
              borderRadius: const .vertical(top: .circular(20)),
              color: Theme.of(context).colorScheme.surfaceContainer,
            ),
            child: Row(
              spacing: 5,
              children: [
                _buildFooterTimer("Total", _totalTimeDisplay),
                _buildFooterTimer("Exercise", _exerciseTimeDisplay),
                _buildFooterTimer("Rest", _restTimeDisplay),

                const Spacer(),

                IconButton(
                  icon: Icon(Icons.done),
                  onPressed: () {},
                ),

                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    clipBehavior: .antiAlias,
                    isScrollControlled: true,
                    builder: (context) => Padding(
                      padding: const .only(top: 20, bottom: 10, left: 5, right: 5),
                      child: ExercisesWidget(
                        onPressed: (Exercise exercise) {
                          setState(() {
                            if (_exercises.isEmpty && _currentExercise == null) {
                              _currentExercise = ExerciseLog.fromExercise(exercise);
                              _exerciseStopwatch.start();
                            } else {
                              _exercises.add(ExerciseLog.fromExercise(exercise));
                            }
                          });
                          Navigator.pop(context);
                        }
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_exercises.isEmpty && _currentExercise == null && _finishedExercises.isEmpty) {
      return Center(
        child: Text("There's no exercises here. Add something"),
      );
    }

    return ListView(
      children: [
        ..._finishedExercises.map((exercise) => Padding(
          padding: const .symmetric(horizontal: 5, vertical: 2.5),
          child: ExerciseLogWidget(
            exercise: exercise,
            isFinished: true,
          ),
        )),
        const SizedBox(height: 10),

        if (_currentExercise != null)
            Container(
              padding: const .symmetric(horizontal: 5),
              margin: const .only(bottom: 10),
              width: double.infinity,
              child: ExerciseLogWidget(
                exercise: _currentExercise!,
                isCurrent: true,
                onAddNewSet: (rest) => setState(() {
                  _restTimer?.cancel();
                  _restStart = DateTime.now();
                  _currentRest = rest;
                  _restTimeDisplay = _getResidueStr(_currentRest);
                  _restTimer = Timer(rest, () {
                    _restStart = null;
                    _restTimeDisplay = _defaultRestDisplayTime;
                  });
                }),
                onFinish: () => setState(() {
                  _finishedExercises.add(_currentExercise!);
            
                  ExerciseLog? first;
                  _exerciseStopwatch.reset();
                  _exerciseTimeDisplay = _defaultDisplayTime;
                  if (_exercises.isNotEmpty) {
                    first = _exercises.removeAt(0);
                    _exerciseStopwatch.start();
                  }
                  _currentExercise = first;
                }),
              ),
            ),

        ..._exercises.map((exercise) => Padding(
          padding: const .symmetric(horizontal: 5, vertical: 2.5),
          child: ExerciseLogWidget(
            exercise: exercise
          ),
        )),
      ],
    );
  }

  Widget _buildFooterTimer(String title, String timeDisplay) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
        borderRadius: .circular(8),
        onTap: () {},
        child: Padding(
          padding: const .all(5),
          child: Column(
            children: [
              Text(timeDisplay),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class ExerciseLogWidget extends StatefulWidget {
  final ExerciseLog exercise;
  final bool isCurrent;
  final bool isFinished;
  final bool isExpanded;
  final VoidCallback? onFinish;
  final Function(Duration)? onAddNewSet;

  const ExerciseLogWidget({
    super.key,
    required this.exercise,
    this.isCurrent = false,
    this.isFinished = false,
    this.onFinish,
    this.onAddNewSet,
  }) :
    assert( !(isCurrent && isFinished) ),
    isExpanded = isCurrent;

  @override
  State<ExerciseLogWidget> createState() => _ExerciseLogWidgetState();
}
class _ExerciseLogWidgetState extends State<ExerciseLogWidget> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildBody(),

        if (_expanded)
          Padding(
            padding: const .symmetric(horizontal: 15),
            child: SizedBox(
              width: double.infinity,
              child: _buildSets(),
            ),
          ),
      ],
    );
  }
  Widget _buildBody() {
    return Material(
      color: (widget.isFinished)
        ? Theme.of(context).colorScheme.surfaceContainer
        : Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
        borderRadius: .circular(8),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const .all(20),
          child: Row(
            children: [
              Text(widget.exercise.name),
              const Spacer(),

              if (widget.isCurrent && widget.exercise.sets.isNotEmpty)
                IconButton(
                  onPressed: widget.onFinish,
                  icon: Icon(Icons.done),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSets() {
    return Material(
      color: (widget.isFinished)
        ? Theme.of(context).colorScheme.surfaceContainerHigh
        : Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(bottom: .circular(8)),
      ),
      child: Column(
        children: [
          ...widget.exercise.sets.map<Widget>((SetLog setL) {
            return SizedBox(
              width: double.infinity,
              child: InkWell(
                borderRadius: .circular(8),
                onTap: () {}, // TODO: edit
                child: Padding(
                  padding: const .all(10),
                  child: Text("${setL.reps}"),
                ),
              ),
            );
          }),

          if (widget.isCurrent)
            Padding(
              padding: const .only(top: 10),
              child: InkWell(
                borderRadius: .circular(8),
                onTap: () async {
                  final maybeSet = await showModalBottomSheet<SetLog?>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) { 
                      return SetConstructor();
                    },
                  );
                      
                  if (maybeSet != null) {
                    setState(() => widget.exercise.sets.add(maybeSet));
                  }

                  widget.onAddNewSet?.call(_defaultRest);
                },
                child: Container(
                  padding: const .all(10),
                  width: double.infinity,
                  child: Center(
                    child: Icon(Icons.add),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SetConstructor extends StatefulWidget {
  const SetConstructor({super.key});

  @override
  State<SetConstructor> createState() => _SetConstructorState();
}
class _SetConstructorState extends State<SetConstructor> {
  late final FocusNode _focusNode;
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _controller = TextEditingController();

    _focusNode.requestFocus();
  }

  @override dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const .all(5),
      child: Column(
        children: [
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: .numberWithOptions(),
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Reps...",
              errorText: _errorText,
            ),
          ),

          const Spacer(),

          Padding(
            padding: const .all(10),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                  onPressed: () {
                    final valueStr = _controller.text;
                    final value = int.tryParse(valueStr);
                    if (value == null) {
                      setState(() => _errorText = "Reps value must be integer!");
                      return;
                    }
                    if (value < 1) {
                      setState(() => _errorText = "Reps value must be bigger than 0!");
                      return;
                    }

                    final setL = SetLog(reps: value);
                    Navigator.pop(context, setL);
                  },
                  child: Text("Done"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
