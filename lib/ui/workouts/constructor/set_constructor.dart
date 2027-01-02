import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'package:workout/data/set.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/utils/text_field_with_buttons.dart';
import 'package:workout/utils/validators.dart';
import 'package:workout/utils/services/settings.dart';


class SetConstructor extends StatefulWidget {
  final SetTemplate? setTemplate;
  final List<Measure> measures;
  final Duration? exerciseRest;
  final ScrollController? scrollController;

  const SetConstructor({
    super.key,
    this.setTemplate,
    required this.measures,
    this.exerciseRest,
    this.scrollController,
  });

  static Future<SetTemplate?> show({
    required BuildContext context,
    SetTemplate? setTemplate,
    required List<Measure> measures,
    Duration? exerciseRest,
  }) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      snap: true,
      snapSizes: [0.5, 0.9],
      initialChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) => SetConstructor(
        scrollController: scrollController,
        setTemplate: setTemplate,
        measures: measures,
        exerciseRest: exerciseRest,
      ),
    ),
  );

  @override
  State<SetConstructor> createState() => _SetConstructorState();
}
class _SetConstructorState extends State<SetConstructor> {
  late final TextEditingController? _repsController;
  late final TextEditingController? _weightController;
  late final TextEditingController? _distanceController;
  late final TextEditingController? _durationController;
  TextEditingController? _restController;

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

    _effort = widget.setTemplate?.effort;
  }

  @override
  void dispose() {
    _repsController?.dispose();
    _weightController?.dispose();
    _distanceController?.dispose();
    _durationController?.dispose();

    _restController?.dispose();
    super.dispose();
  }

  Color? _getFgForBg(Color? bg) {
    if (bg == null) return null;

    return bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<BehaviorSettingsProvider>();
    _restController ??= TextEditingController(text:
      widget.setTemplate?.rest?.inSeconds.toString() ??
      widget.exerciseRest?.inSeconds.toString() ??
      settings.defaultRest.inSeconds.toString()
    );

    return Container(
      width: double.infinity,
      margin: .only(
        bottom: MediaQuery.of(context).padding.bottom + MediaQuery.of(context).viewInsets.bottom,
      ),
      padding: .symmetric(horizontal: 10, vertical: 5),
      child: Column(
        mainAxisAlignment: .spaceBetween,
        children: [
          Flexible(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: Column(
                spacing: 10,
                children: [
                  Container(
                    height: 8,
                    margin: .symmetric(vertical: 10, horizontal: MediaQuery.of(context).size.width * 0.4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline,
                      borderRadius: .circular(10),
                    ),
                  ),

                  if (_repsController != null)
                    TextFieldWithButtons(
                      controller: _repsController,
                      label: "Reps",
                      validator: (v) => validateInt(v, min: 1),
                      parser: int.tryParse,
                      step: settings.repsStep,
                    ),

                  if (_weightController != null)
                    TextFieldWithButtons(
                      controller: _weightController,
                      label: "Weight",
                      validator: (v) => validateDouble(v, min: 0.001),
                      parser: double.tryParse,
                      step: settings.weightStep,
                    ),

                  if (_distanceController != null)
                    TextFieldWithButtons(
                      controller: _distanceController,
                      label: "Distance",
                      validator: (v) => validateDouble(v, min: 0.001),
                      parser: double.tryParse,
                      step: settings.distanceStep,
                    ),

                  if (_durationController != null)
                    TextFieldWithButtons(
                      controller: _durationController,
                      label: "Duration",
                      validator: (v) => validateInt(v, min: 1),
                      parser: int.tryParse,
                      step: settings.durationStep,
                    ),

                  TextFieldWithButtons(
                    controller: _restController!,
                    label: "Rest",
                    validator: (v) => validateInt(v, min: 1),
                    parser: int.tryParse,
                    step: settings.restStep,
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
                ],
              ),
            ),
          ),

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
                      final v = int.tryParse(_repsController.text);
                      if (v == null) return;
                      reps = v;
                    } else {
                      reps = null;
                    }

                    final double? weight;
                    if (_weightController != null) {
                      final v = double.tryParse(_weightController.text);
                      if (v == null) return;
                      weight = v;
                    } else {
                      weight = null;
                    }

                    final double? distance;
                    if (_distanceController != null) {
                      final v = double.tryParse(_distanceController.text);
                      if (v == null) return;
                      distance = v;
                    } else {
                      distance = null;
                    }

                    final int? duration;
                    if (_durationController != null) {
                      final v = int.tryParse(_durationController.text);
                      if (v == null) return;
                      duration = v;
                    } else {
                      duration = null;
                    }

                    final r = int.tryParse(_restController!.text);
                    if (r == null) {
                      return;
                    }
                    final rest = Duration(seconds: r);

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
