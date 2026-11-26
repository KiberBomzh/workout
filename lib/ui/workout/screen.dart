import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../exercises/widget.dart';
import './exercise.dart';
import 'package:workout/data/workout.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';


const String _defaultDisplayTime = '0:00:00';
const String _defaultRestDisplayTime = '00:00';
const Duration defaultRest = Duration(minutes: 2);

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
  Duration _currentRest = defaultRest;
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
    _restTimer?.cancel();

    _totalStopwatch.stop();
    _exerciseStopwatch.stop();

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
      body: SafeArea(
        child: Column(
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
                    onPressed: () {
                      final elapsed = _totalStopwatch.elapsed;
                      final workout = WorkoutLog(
                        durationInSeconds: elapsed.inSeconds,
                        date: DateTime.now().subtract(elapsed),
                      );
                      workout.exercises.addAll(_finishedExercises);
                      Boxes.workouts.put(workout);
                      Navigator.pop(context);
                    },
                  ),

                  IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      clipBehavior: .antiAlias,
                      isScrollControlled: true,
                      builder: (context) => Container(
                        padding: const .only(
                          top: 20,
                          bottom: 10,
                          left: 5,
                          right: 5,
                        ),
                        height: MediaQuery.of(context).size.height * 0.8,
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
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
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
