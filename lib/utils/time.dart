import 'dart:async';
import 'package:material_ui/material_ui.dart';


class TimerWidget extends StatefulWidget {
  final Duration total;
  final DateTime start;

  const TimerWidget({
    super.key,
    required this.total,
    required this.start,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}
class _TimerWidgetState extends State<TimerWidget> {
  String _primaryDisplayTime = "00:00";
  String _secondaryDisplayTime = "00:00";
  bool _swapDisplayTime = false;
  double _value = 0.0;

  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _calculateDisplayTime();
    _ticker = Timer.periodic(Duration(seconds: 1), (_) {
      if ( DateTime.now().isAfter(widget.start.add(widget.total)) && mounted) {
        Navigator.pop(context);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  void _calculateDisplayTime() {
    final now = DateTime.now();
    final difference = now.difference(widget.start);
    final residue = widget.total - difference;
    _value = (widget.total.inMilliseconds - difference.inMilliseconds) / widget.total.inMilliseconds;
    if (_swapDisplayTime) {
      _primaryDisplayTime = _formatTime(difference);
      _secondaryDisplayTime= _formatTime(residue);
    } else {
      _primaryDisplayTime = _formatTime(residue);
      _secondaryDisplayTime = _formatTime(difference);
    }
  }

  String _formatTime(Duration time) {
    final s = time.toString();
    int start = s.indexOf(':') + 1;
    if (!s.startsWith('0')) {
      start = 0;
    }
    final end = s.indexOf('.');
    return s.substring(start, end);
  }


  @override
  Widget build(BuildContext context) {
    _calculateDisplayTime();
    final size = MediaQuery.of(context).size.width - 50;

    return Material(
      type: .transparency,
      child: InkWell(
        onTap: () => setState(() => _swapDisplayTime = !_swapDisplayTime),
        child: SizedBox.expand(
          child: Stack(
            alignment: .center,
            children: [
              CircularProgressIndicator(
                value: _value,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                // valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.primary),
                strokeWidth: 10,
                strokeCap: .round,
                constraints: BoxConstraints.expand(
                  width: size,
                  height: size,
                )
              ),
              Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                children: [
                  Text(_primaryDisplayTime,
                    style: TextStyle(
                      fontSize: 50,
                      fontWeight: .bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(_secondaryDisplayTime,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: .bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StopwatchWidget extends StatefulWidget {
  final Stopwatch stopwatch;

  const StopwatchWidget({
    super.key,
    required this.stopwatch,
  });

  @override
  State<StopwatchWidget> createState() => _StopwatchWidgetState();
}
class _StopwatchWidgetState extends State<StopwatchWidget> {
  String _displayTime = "00:00";
  late final Timer _ticker;

  Duration get _elapsed => widget.stopwatch.elapsed;

  @override
  void initState() {
    super.initState();
    _displayTime = _formatTime(_elapsed);
    _ticker = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _formatTime(Duration time) {
    final s = time.toString();
    int start = s.indexOf(':') + 1;
    if (!s.startsWith('0')) {
      start = 0;
    }
    final end = s.indexOf('.');
    return s.substring(start, end);
  }


  @override
  Widget build(BuildContext context) {
    _displayTime = _formatTime(_elapsed);
    final size = MediaQuery.of(context).size.width - 50;

    return SizedBox.expand(
      child: Stack(
        alignment: .center,
        children: [
          CircularProgressIndicator(
            value: 0,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            strokeWidth: 10,
            strokeCap: .round,
            constraints: BoxConstraints.expand(
              width: size,
              height: size,
            )
          ),
          Text(_displayTime,
            style: TextStyle(
              fontSize: 50,
              fontWeight: .bold,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
