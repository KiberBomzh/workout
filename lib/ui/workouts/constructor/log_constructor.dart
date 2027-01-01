import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import 'package:flutter_ringtone_player_plus/flutter_ringtone_player_plus.dart';
import 'package:provider/provider.dart';

import 'package:workout/data/workout.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';

import 'package:workout/ui/exercises/screen.dart';
import 'package:workout/utils/ask_before.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/services/settings.dart';
import 'package:workout/utils/time.dart';

import './bottom_bar.dart';
import './exercise.dart';
import './exercise_constructor.dart';
import './set.dart';
import './set_constructor.dart';


const String _defaultDisplayTime = '0:00:00';
const String _defaultRestDisplayTime = '00:00';

class WorkoutLogConstructor extends StatefulWidget {
  final WorkoutTemplate workout;
  final String Function() getCurrentWorkoutName;
  final Color Function() getCurrentWorkoutColor;
  final VoidCallback? onFinish;

  const WorkoutLogConstructor({
    super.key,
    required this.workout,
    required this.getCurrentWorkoutName,
    required this.getCurrentWorkoutColor,
    this.onFinish,
  });

  @override
  State<WorkoutLogConstructor> createState() => _WorkoutLogConstructorState();
}

class _WorkoutLogConstructorState extends State<WorkoutLogConstructor> {
  late BehaviorSettingsProvider _behaviorSettings;

  final List<ExerciseTemplate> _unfinishedExercises = [];
  final List<ExerciseLog> _finishedExercises = [];
  ExerciseTemplate? _currentExercise;
  final List<SetTemplate> _finishedSets = [];
  final List<SetTemplate> _unfinishedSets = [];

  late final Timer? _ticker;

  final Stopwatch _totalStopwatch = Stopwatch();
  String _totalTimeDisplay = _defaultDisplayTime;

  final Stopwatch _exerciseStopwatch = Stopwatch();
  String _exerciseTimeDisplay = _defaultDisplayTime;

  late final RingtonePlayer _ringtonePlayer;
  Timer? _restTimer;
  DateTime? _restStart;
  Duration? _currentRest;
  String _restTimeDisplay = _defaultRestDisplayTime;

  bool get _isThereCurrentExercise => _currentExercise != null;


  @override
  void initState() {
    super.initState();
    _unfinishedExercises.addAll( widget.workout.exercises.map((e) => e.copyWith()) );
    if (_unfinishedExercises.isNotEmpty) {
      _currentExercise = _unfinishedExercises.removeAt(0);
      _setUnfinishedSets();
      _exerciseStopwatch.start();
    }

    _ringtonePlayer = RingtonePlayer();

    _totalStopwatch.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _totalTimeDisplay = _getElapsedStr(_totalStopwatch.elapsed);

          if (_isThereCurrentExercise) {
            _exerciseTimeDisplay = _getElapsedStr(_exerciseStopwatch.elapsed);
          } else {
            _exerciseTimeDisplay = _defaultDisplayTime;
          }

          if (_restStart != null) {
            final now = DateTime.now();
            final difference = now.difference(_restStart!);
            final residue = _currentRest! - difference;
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
    int index = s.indexOf(':') + 1;
    if (!s.startsWith('0')) {
      index = 0;
    }
    return s.substring(index);
  }


  Future<void> _finish() async {
    final duration = _totalStopwatch.elapsed;
    final name = widget.getCurrentWorkoutName();
    final color = widget.getCurrentWorkoutColor();
    final workout = WorkoutLog(
      date: DateTime.now().subtract(duration), 
      durationInSeconds: duration.inSeconds,
      name: name,
      colorAsInt: color.toARGB32(),
    );
    workout.exercises.addAll(_finishedExercises);
    Boxes.workoutLogs.put(workout);
    if (mounted) Navigator.pop(context);
    widget.onFinish?.call();
  }

  void _addNewExercise() => Navigator.push(context,
    MaterialPageRoute(
      builder: (context) => ExercisesScreen(
        onPressed: (Exercise exercise) async {
          final result = await showModalBottomSheet<ExerciseTemplate?>(
            context: context,
            isScrollControlled: true,
            builder: (context) => ExerciseTemplateConstructor(
              exercise: exercise,
              onCancel: () => Navigator.pop(context),
              onDone: (e) => Navigator.pop(context, e),
            ),
          );
          if (context.mounted && result != null) {
            setState(() {
              final exerciseTemplate = result;
              _unfinishedExercises.add(exerciseTemplate);
              if (_currentExercise == null) _nextExercise();
            });
            Navigator.pop(context);
          }
        },
      ),
    ),
  );

  void _finishExercise() => setState(() {
    _currentExercise!.sets.clear();
    final e = ExerciseLog.fromTemplate(_currentExercise!, duration: _exerciseStopwatch.elapsed);
    for (final s in _finishedSets) {
      e.sets.add(s.asLog);
    }
    _finishedExercises.add(e);
    _nextExercise();
  });

  void _setUnfinishedSets() {
    if (_currentExercise!.sets.isNotEmpty) {
      _unfinishedSets.addAll(_currentExercise!.sets);
      return;
    }

    if (!_behaviorSettings.showOldSetsAsUnfinished) return;

    if (_currentExercise!.exercise == null) return;
    final List<Measure> currentMeasures = _currentExercise!.measures.map((i) => Measure.values[i]).toList();
    final Query? query;
    if (currentMeasures.isEmpty) {
      query = null;
    } else if (currentMeasures.length == 1) {
      query = Boxes.exerciseLogs.query(ExerciseLog_.exerciseRelation
        .equals(_currentExercise!.exercise!.id)
        .and(ExerciseLog_.measures.equals(currentMeasures[0].index))
      ).order(ExerciseLog_.id, flags: Order.descending).build();
    } else if (currentMeasures.length == 2) {
      query = Boxes.exerciseLogs.query(ExerciseLog_.exerciseRelation
        .equals(_currentExercise!.exercise!.id)
        .and(ExerciseLog_.measures.equals(currentMeasures[0].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[1].index))
      ).order(ExerciseLog_.id, flags: Order.descending).build();
    } else if (currentMeasures.length == 3) {
      query = Boxes.exerciseLogs.query(ExerciseLog_.exerciseRelation
        .equals(_currentExercise!.exercise!.id)
        .and(ExerciseLog_.measures.equals(currentMeasures[0].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[1].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[2].index))
      ).order(ExerciseLog_.id, flags: Order.descending).build();
    } else { // 4 is max, so it's all measures at once
      query = Boxes.exerciseLogs.query(ExerciseLog_.exerciseRelation
        .equals(_currentExercise!.exercise!.id)
        .and(ExerciseLog_.measures.equals(currentMeasures[0].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[1].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[2].index))
        .and(ExerciseLog_.measures.equals(currentMeasures[3].index))
      ).order(ExerciseLog_.id, flags: Order.descending).build();
    }

    final ExerciseLog? e = query?.findFirst();
    if (e != null) {
      _unfinishedSets.addAll(e.sets.map<SetTemplate>((s) => s.asTemplate).toList());
    }

    query?.close();
  }

  void _onNextExercise() => setState(() {
    _exerciseStopwatch.stop();
    _exerciseStopwatch.reset();
    _exerciseTimeDisplay = _defaultDisplayTime;
    if (_unfinishedExercises.isNotEmpty) {
      _exerciseStopwatch.start();
    }
  });

  void _nextExercise() => setState(() {
    _currentExercise = null;
    _finishedSets.clear();
    _unfinishedSets.clear();
    _onNextExercise();
    if (_unfinishedExercises.isNotEmpty) {
      _currentExercise = _unfinishedExercises.removeAt(0);
      _setUnfinishedSets();
    }
  });

  void _reorderUnfinishedExercises(int oldIndex, int newIndex) => setState(() {
    final e = _unfinishedExercises.removeAt(oldIndex);
    _unfinishedExercises.insert(newIndex, e);
  });

  void _deleteUnfinishedExercise(int index) =>
    setState(() => _unfinishedExercises.removeAt(index));

  void _onAddNewSet(Duration rest) => setState(() {
    _restTimer?.cancel();
    _restStart = DateTime.now();
    _currentRest = rest;
    _restTimeDisplay = _getResidueStr(_currentRest!);
    _restTimer = Timer(rest, () {
      _restStart = null;
      _restTimeDisplay = _defaultRestDisplayTime;
      _ringtonePlayer.play(
        const RingtoneSource.asset('assets/sounds/beep.wav'),
        options: const PlaybackOptions(
          usage: .media,
        ),
      );
    });

    if (_behaviorSettings.openTimerAfterFinishedSet) {
      _showTimerWidget();
    }
  });

  Future<void> _addNewSet() async {
    final maybe = await _setConstructorDialog(exercise: _currentExercise!);
    if (maybe != null) {
      final set = maybe;
      setState(() {
        _finishedSets.add(set);
        if (_unfinishedSets.isNotEmpty) _unfinishedSets.removeAt(0);
        _onAddNewSet(set.rest!);
      });
    }
  }

  void _addSetFromFinished(int index) async {
    final set = _finishedSets[index].copyWith(); // SetConstructor will change the set
    final maybe = await _setConstructorDialog(exercise: _currentExercise!, set: set);
    if (maybe != null) {
      final set = maybe;
      setState(() {
        _finishedSets.add(set);
        if (_unfinishedSets.isNotEmpty) _unfinishedSets.removeAt(0);
        _onAddNewSet(set.rest!);
      });
    }
  }

  void _addSetFromUnfinished(int index) async {
    final set = _unfinishedSets[index].copyWith(); // SetConstructor will change the set
    final maybe = await _setConstructorDialog(exercise: _currentExercise!, set: set);
    if (maybe != null) {
      final set = maybe;
      setState(() {
        _finishedSets.add(set);
        _unfinishedSets.removeAt(0);
        _onAddNewSet(set.rest!);
      });
    }
  }

  Future<void> _editFinishedSet(int index) async {
    final set = _finishedSets[index];
    final maybe = await _setConstructorDialog(exercise: _currentExercise!, set: set);
    if (maybe != null) {
      setState(() {});
    }
  }

  Future<SetTemplate?> _setConstructorDialog({
    required ExerciseTemplate exercise,
    SetTemplate? set,
  }) => showModalBottomSheet<SetTemplate?>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SetConstructor(
      measures: exercise.measures.map((i) => Measure.values[i]).toList(),
      exerciseRest: exercise.rest,
      setTemplate: set,
    ),
  );

  Future<void> _showTimerWidget() => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => TimerWidget(
      total: _currentRest!,
      start: _restStart!,
    ),
  );

  Future<void> _showStopwatchWidget(Stopwatch stopwatch) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => StopwatchWidget(
      stopwatch: stopwatch,
    ),
  );


  @override
  Widget build(BuildContext context) {
    _behaviorSettings = context.watch();
    _currentRest ??= _behaviorSettings.defaultRest;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              ..._finishedExercises.map((exercise) => Padding(
                padding: const .symmetric(horizontal: 5, vertical: 2.5),
                child: ExerciseWidget(
                  exercise: exercise,
                  color: colorScheme.surfaceContainerLow,
                  dismissable: false,
                  trailing: const Icon(Icons.done_all),
                  child: Material(
                    color: colorScheme.surfaceContainer,
                    clipBehavior: .antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: .vertical(bottom: .circular(8)),
                    ),
                    child: Column(
                      children: exercise.sets.asMap().entries.map((entry) {
                        final index = entry.key;
                        final set = entry.value;

                        return Padding(
                          padding: const .all(5),
                          child: SetWidget(
                            set: set,
                            index: (index + 1).toString(),
                            foregroundColor: colorScheme.onSurface,
                            onTap: () {},
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              )),

              const SizedBox(height: 10),
              if (_currentExercise != null)
                Container(
                  padding: const .symmetric(horizontal: 5),
                  margin: const .only(bottom: 10),
                  width: double.infinity,
                  child: ExerciseWidget(
                    key: ValueKey(_currentExercise!),
                    exercise: _currentExercise!,
                    color: colorScheme.surfaceContainerHigh,
                    expanded: true,
                    onDelete: _nextExercise,
                    trailing: IconButton(
                      icon: const Icon(Icons.done),
                      style: IconButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.primary,
                      ),
                      onPressed: (_finishedSets.isNotEmpty) ? () => askBefore(
                        context: context,
                        action: _finishExercise,
                      ) : null,
                    ),
                    child: Material(
                      color: colorScheme.surfaceContainerHighest,
                      clipBehavior: .antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: .vertical(bottom: .circular(8)),
                      ),
                      child: Column(
                        children: [
                          ..._finishedSets.asMap().entries.map((entry) {
                            final index = entry.key;
                            final set = entry.value;

                            return Padding(
                              padding: const .all(5),
                              child: SetWidget(
                                set: set,
                                index: (index + 1).toString(),
                                foregroundColor: colorScheme.onSurface,
                                onEdit: () => _editFinishedSet(index),
                                onTap: () => _addSetFromFinished(index),
                              ),
                            );
                          }),
                          ..._unfinishedSets.asMap().entries.map((entry) {
                            final index = entry.key;
                            final set = entry.value;

                            return Padding(
                              padding: const .all(5),
                              child: SetWidget(
                                set: set,
                                index: (index + 1 + _finishedSets.length).toString(),
                                foregroundColor: colorScheme.outline,
                                onTap: () => _addSetFromUnfinished(index),
                              ),
                            );
                          }),

                          Padding(
                            padding: const .only(top: 10),
                            child: InkWell(
                              borderRadius: .circular(8),
                              onTap: _addNewSet,
                              child: Container(
                                padding: const .all(10),
                                width: double.infinity,
                                child: Center(
                                  child: const Icon(Icons.add),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              ReorderableListView.builder(
                buildDefaultDragHandles: false,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                onReorderItem: _reorderUnfinishedExercises,
                itemCount: _unfinishedExercises.length,
                itemBuilder: (context, index) {
                  final exercise = _unfinishedExercises[index];

                  return Padding(
                    key: ValueKey(exercise),
                    padding: const .symmetric(horizontal: 5, vertical: 2.5),
                    child: ExerciseWidget(
                      exercise: exercise,
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      expandable: exercise.sets.isNotEmpty,
                      dragHandle: ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_indicator),
                      ),
                      onDelete: () => _deleteUnfinishedExercise(index),
                      child: Material(
                        color: colorScheme.surfaceContainerHigh,
                        clipBehavior: .antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: .vertical(bottom: .circular(8)),
                        ),
                        child: Column(
                          children: exercise.sets.asMap().entries.map((entry) {
                            final index = entry.key;
                            final set = entry.value;

                            return Padding(
                              padding: const .all(5),
                              child: SetWidget(
                                set: set,
                                index: (index + 1).toString(),
                                foregroundColor: colorScheme.outline,
                                onTap: () {},
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        WorkoutBottomBar(
          children: [
            _buildTimers(),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.done),
              onPressed: () => askBefore(
                context: context,
                action: _finish,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addNewExercise,
            ),
            // buttons: finish, add new exercise
          ],
        ),
      ],
    );
  }

  Widget _buildTimers() {
    return Row(
      spacing: 5,
      children: [
        _buildTimer("Total", _totalTimeDisplay,
          onTap: () => _showStopwatchWidget(_totalStopwatch),
        ),
        _buildTimer("Exercise", _exerciseTimeDisplay,
          onTap: _exerciseStopwatch.isRunning ? () => _showStopwatchWidget(_exerciseStopwatch) : null,
        ),
        _buildTimer("Rest", _restTimeDisplay,
          onTap: _restStart != null ? _showTimerWidget : null,
        ),
      ],
    );
  }

  Widget _buildTimer(String title, String timeDisplay, {VoidCallback? onTap}) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const .all(5),
          child: Column(
            children: [
              Text(timeDisplay, style: TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
              )),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
