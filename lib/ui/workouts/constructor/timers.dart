import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_ringtone_player_plus/flutter_ringtone_player_plus.dart';


const String _defaultDisplayTime = '0:00:00';
const String _defaultRestDisplayTime = '00:00';


class TimersWidget extends StatefulWidget {
  final Duration defaultRest;
  final bool isThereCurrentExercise; // only for init, after - _isThereCurrentExercise in State

  const TimersWidget({
    super.key,
    required this.defaultRest,
    required this.isThereCurrentExercise,
  });

  @override
  State<TimersWidget> createState() => TimersWidgetState();
}

class TimersWidgetState extends State<TimersWidget> {
  late final Timer? _ticker;

  final Stopwatch _totalStopwatch = Stopwatch();
  String _totalTimeDisplay = _defaultDisplayTime;

  final Stopwatch _exerciseStopwatch = Stopwatch();
  String _exerciseTimeDisplay = _defaultDisplayTime;

  late final RingtonePlayer _ringtonePlayer;
  Timer? _restTimer;
  DateTime? _restStart;
  late Duration _currentRest = widget.defaultRest;
  String _restTimeDisplay = _defaultRestDisplayTime;

  late bool _isThereCurrentExercise = widget.isThereCurrentExercise;


  @override
  void initState() {
    super.initState();
    _totalStopwatch.start();
    _ringtonePlayer = RingtonePlayer();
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


  void addNewSet(Duration rest) => setState(() {
    _restTimer?.cancel();
    _restStart = DateTime.now();
    _currentRest = rest;
    _restTimeDisplay = _getResidueStr(_currentRest);
    _restTimer = Timer(rest, () {
      _restStart = null;
      _restTimeDisplay = _defaultRestDisplayTime;
      _ringtonePlayer.play(
        const RingtoneSource.asset('assets/sounds/beep.wav'),
        options: const PlaybackOptions(
          usage: .alarm,
        ),
      );
    });
  });

  void finishExercise(bool haveUnfinished) => setState(() {
    _exerciseStopwatch.stop();
    _exerciseStopwatch.reset();
    _exerciseTimeDisplay = _defaultDisplayTime;
    if (haveUnfinished) {
      _exerciseStopwatch.start();
    }
  });

  void setCurrentExercise(bool isThere) => setState(() => _isThereCurrentExercise = isThere);
  void startExerciseStopwatch() => _exerciseStopwatch.start();

  Duration getTotalElapsed() => _totalStopwatch.elapsed;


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
    return Row(
      spacing: 5,
      children: [
        _buildTimer("Total", _totalTimeDisplay),
        _buildTimer("Exercise", _exerciseTimeDisplay),
        _buildTimer("Rest", _restTimeDisplay),
      ],
    );
  }

  Widget _buildTimer(String title, String timeDisplay) {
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
