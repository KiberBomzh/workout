import 'package:material_ui/material_ui.dart';

import './screen.dart';
import 'package:workout/data/set.dart';
import 'package:workout/data/exercise.dart';


class SetConstructor extends StatefulWidget {
  final SetTemplate? setTemplate;
  final List<Measure> measures;
  final Duration? exerciseRest;

  const SetConstructor({
    super.key,
    this.setTemplate,
    required this.measures,
    this.exerciseRest,
  });

  @override
  State<SetConstructor> createState() => _SetConstructorState();
}
class _SetConstructorState extends State<SetConstructor> {
  late final TextEditingController? _repsController;
  String? _repsErrorText;

  late final TextEditingController? _weightController;
  String? _weightErrorText;

  late final TextEditingController? _distanceController;
  String? _distanceErrorText;

  late final TextEditingController? _durationController;
  String? _durationErrorText;


  late final TextEditingController _restController;
  String? _restErrorText;

  Effort? _effort;

  @override
  void initState() {
    super.initState();
    if (widget.measures.contains(Measure.reps)) {
      _repsController = TextEditingController(text: widget.setTemplate?.reps.toString());
    } else {
      _repsController = null;
    }

    if (widget.measures.contains(Measure.weight)) {
      _weightController = TextEditingController(text: widget.setTemplate?.weight.toString());
    } else {
      _weightController = null;
    }

    if (widget.measures.contains(Measure.distance)) {
      _distanceController = TextEditingController(text: widget.setTemplate?.distance.toString());
    } else {
      _distanceController = null;
    }

    if (widget.measures.contains(Measure.duration)) {
      _durationController = TextEditingController(text: widget.setTemplate?.duration.toString());
    } else {
      _durationController = null;
    }

    _restController = TextEditingController(text:
      widget.setTemplate?.rest?.inSeconds.toString() ??
      widget.exerciseRest?.inSeconds.toString() ??
      defaultRest.inSeconds.toString()
    );
    _effort = widget.setTemplate?.effort;
  }

  @override
  void dispose() {
    _repsController?.dispose();
    _weightController?.dispose();
    _distanceController?.dispose();
    _durationController?.dispose();

    _restController.dispose();
    super.dispose();
  }

  int? _validateReps(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _repsErrorText = "Reps value must be an integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _repsErrorText = "Reps value must be bigger than 0!");
      return null;
    }

    setState(() => _repsErrorText = null);
    return v;
  }
  double? _validateWeight(String value) {
    final v = double.tryParse(value);
    if (v == null) {
      setState(() => _weightErrorText = "Weight value must be a number!");
      return null;
    }
    if (v < 1) {
      setState(() => _weightErrorText = "Weight value must be bigger than 0!");
      return null;
    }

    setState(() => _weightErrorText = null);
    return v;
  }
  double? _validateDistance(String value) {
    final v = double.tryParse(value);
    if (v == null) {
      setState(() => _distanceErrorText = "Distance value must be a number!");
      return null;
    }
    if (v < 1) {
      setState(() => _distanceErrorText = "Distance value must be bigger than 0!");
      return null;
    }

    setState(() => _distanceErrorText = null);
    return v;
  }
  int? _validateDuration(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _durationErrorText = "Duration value must be an integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _durationErrorText = "Duration value must be bigger than 0!");
      return null;
    }

    setState(() => _durationErrorText = null);
    return v;
  }

  Duration? _validateRest(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _restErrorText = "Rest value must be an integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _restErrorText = "Reps value must be bigger than 0!");
      return null;
    }

    setState(() => _restErrorText = null);
    return Duration(seconds: v);
  }

  Color? _getFgForBg(Color? bg) {
    if (bg == null) return null;

    return bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.7,
      margin: .only(
        bottom: MediaQuery.of(context).padding.bottom + MediaQuery.of(context).viewInsets.bottom,
      ),
      padding: .only(
        bottom: 5,
        top: 20,
        left: 10,
        right: 10,
      ),
      child: Column(
        spacing: 10,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),

          if (_repsController != null)
            TextField(
              controller: _repsController,
              keyboardType: .numberWithOptions(),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Reps...",
                errorText: _repsErrorText,
              ),
              onChanged: _validateReps,
            ),

          if (_weightController != null)
            TextField(
              controller: _weightController,
              keyboardType: .numberWithOptions(),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Weight...",
                errorText: _weightErrorText,
              ),
              onChanged: _validateWeight,
            ),

          if (_distanceController != null)
            TextField(
              controller: _distanceController,
              keyboardType: .numberWithOptions(),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Distance...",
                errorText: _distanceErrorText,
              ),
              onChanged: _validateDistance,
            ),

          if (_durationController != null)
            TextField(
              controller: _durationController,
              keyboardType: .numberWithOptions(),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Duration (in seconds)...",
                errorText: _durationErrorText,
              ),
              onChanged: _validateDuration,
            ),

          TextField(
            controller: _restController,
            keyboardType: .numberWithOptions(),
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Rest (in seconds)...",
              errorText: _restErrorText,
            ),
            onChanged: _validateRest,
          ),

          SizedBox(
            width: double.infinity,
            child: SegmentedButton<Effort>(
              showSelectedIcon: false,
              emptySelectionAllowed: true,
              segments: Effort.values.map<ButtonSegment<Effort>>((value) {
                return ButtonSegment(
                  value: value,
                  label: Text(value.to_string()),
                );
              }).toList(),
              selected: (_effort != null)
                ? {_effort!}
                : {},
              onSelectionChanged: (Set<Effort> newSelection) {
                setState(() {
                  _effort = newSelection.first;
                });
              },
              style: SegmentedButton.styleFrom(
                foregroundColor: _effort?.getColor(),
                selectedBackgroundColor: _effort?.getColor(),
                selectedForegroundColor: _getFgForBg(_effort?.getColor()),
                shape: RoundedRectangleBorder(
                  borderRadius: .circular(12),
                ),
                side: BorderSide(
                  color: (_effort != null)
                    ? _effort!.getColor()
                    : Theme.of(context).colorScheme.onSurface,
                ),
              ),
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
                    final int? reps;
                    if (_repsController != null) {
                      final v  = _validateReps(_repsController.text);
                      if (v == null) return;
                      reps = v;
                    } else {
                      reps = null;
                    }

                    final double? weight;
                    if (_weightController != null) {
                      final v = _validateWeight(_weightController.text);
                      if (v == null) return;
                      weight = v;
                    } else {
                      weight = null;
                    }

                    final double? distance;
                    if (_distanceController != null) {
                      final v = _validateDistance(_distanceController.text);
                      if (v == null) return;
                      distance = v;
                    } else {
                      distance = null;
                    }

                    final int? duration;
                    if (_durationController != null) {
                      final v = _validateDuration(_durationController.text);
                      if (v == null) return;
                      duration = v;
                    } else {
                      duration = null;
                    }

                    final rest = _validateRest(_restController.text);
                    if (rest == null) {
                      return;
                    }

                    final SetTemplate setTemplate;
                    if (widget.setTemplate == null) {
                      setTemplate = SetTemplate();
                    } else {
                      setTemplate = widget.setTemplate!;
                    }
                    setTemplate.reps = reps;
                    setTemplate.weight = weight;
                    setTemplate.distance = distance;
                    setTemplate.duration = duration;
                    setTemplate.effort = _effort;
                    setTemplate.rest = rest;
                    Navigator.pop(context, setTemplate);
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
