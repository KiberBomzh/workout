import 'package:material_ui/material_ui.dart';

import './screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';
import 'package:workout/utils/ask_before.dart';


class ExerciseLogWidget extends StatefulWidget {
  final ExerciseLog exercise;
  final bool isCurrent;
  final bool isFinished;
  final bool isExpanded;
  final VoidCallback? onFinish;
  final Function(Duration)? onAddNewSet;
  final Widget? dragHandle;

  const ExerciseLogWidget({
    super.key,
    required this.exercise,
    this.isCurrent = false,
    this.isFinished = false,
    this.onFinish,
    this.onAddNewSet,
    this.dragHandle,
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
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Column(
      children: [
        _buildBody(),

        ClipRect(
          child: AnimatedAlign(
            duration: duration,
            curve: Curves.easeInOut,
            alignment: .topCenter,
            heightFactor: _expanded ? 1.0 : 0.0,
            child: Padding(
              padding: const .symmetric(horizontal: 15),
              child: SizedBox(
                width: double.infinity,
                child: _buildSets(),
              ),
            ),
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
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const .all(20),
          child: Row(
            children: [
              Text(widget.exercise.exercise.target?.name ?? ''),
              const Spacer(),

              if (widget.isCurrent)
                IconButton(
                  icon: const Icon(Icons.done),
                  onPressed: (widget.exercise.sets.isNotEmpty)
                    ? () => askBefore(
                        context: context,
                        action: widget.onFinish,
                      )
                    : null,
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),

              if (widget.isFinished)
                Icon(Icons.done_all, color: Theme.of(context).colorScheme.secondary),

              if (!widget.isFinished && !widget.isCurrent && widget.dragHandle != null)
                widget.dragHandle!,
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
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(bottom: .circular(8)),
      ),
      child: Column(
        children: [
          ...widget.exercise.sets.asMap().entries.map<Widget>((entry) {
            final index = entry.key;
            final setL = entry.value;

            return SizedBox(
              width: double.infinity,
              child: InkWell(
                borderRadius: .circular(8),
                onTap: (widget.isCurrent)
                  ? () async {
                    final maybe = await showModalBottomSheet<(SetLog, Duration)?>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) { 
                        return SetConstructor(setLog: setL);
                      },
                    );
                      
                    if (maybe != null) {
                      final (setLog, rest) = maybe;
                      setState(() {
                        widget.exercise.sets.removeAt(index);
                        widget.exercise.sets.insert(index, setLog);
                      });
                    }
                  }
                  : () {},
                child: Padding(
                  padding: const .all(10),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Container(
                        padding: const .only(right: 3),
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(
                              width: 5,
                              color: setL.effort?.getColor() ?? Theme.of(context).colorScheme.secondary,
                            )
                          ),
                        ),
                        child: Text((index + 1).toString()),
                      ),
                      Text("${setL.reps}"),
                    ],
                  ),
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
                  final maybe = await showModalBottomSheet<(SetLog, Duration)?>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) { 
                      return SetConstructor();
                    },
                  );
                  if (maybe != null) {
                    final (setLog, rest) = maybe;
                    setState(() => widget.exercise.sets.add(setLog));
                    widget.onAddNewSet?.call(rest);
                  }

                },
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
    );
  }
}

class SetConstructor extends StatefulWidget {
  final SetLog? setLog;
  const SetConstructor({
    super.key,
    this.setLog,
  });

  @override
  State<SetConstructor> createState() => _SetConstructorState();
}
class _SetConstructorState extends State<SetConstructor> {
  late final FocusNode _repsFocusNode;
  late final TextEditingController _repsController;
  String? _repsErrorText;

  late final TextEditingController _restController;
  String? _restErrorText;

  Effort? _effort;

  @override
  void initState() {
    super.initState();
    _repsFocusNode = FocusNode();
    _repsController = TextEditingController(text: widget.setLog?.reps.toString());
    _restController = TextEditingController(text: defaultRest.inSeconds.toString());
    _effort = widget.setLog?.effort;

    _repsFocusNode.requestFocus();
  }

  @override dispose() {
    _repsFocusNode.dispose();
    _repsController.dispose();
    _restController.dispose();
    super.dispose();
  }

  int? _validateReps(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _repsErrorText = "Reps value must be integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _repsErrorText = "Reps value must be bigger than 0!");
      return null;
    }

    setState(() => _repsErrorText = null);
    return v;
  }

  Duration? _validateRest(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _restErrorText = "Rest value must be integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _restErrorText = "Reps value must be bigger than 0!");
      return null;
    }

    setState(() => _restErrorText = null);
    return Duration(seconds: v);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const .all(5),
      child: Column(
        spacing: 10,
        children: [
          const SizedBox(height: 20),

          TextField(
            controller: _repsController,
            focusNode: _repsFocusNode,
            keyboardType: .numberWithOptions(),
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Reps...",
              errorText: _repsErrorText,
            ),
            onChanged: _validateReps,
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
                selectedBackgroundColor: Colors.black.withAlpha(0),
                selectedForegroundColor: _effort?.getColor(),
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
                    final reps = _validateReps(_repsController.text);
                    if (reps == null) {
                      return;
                    }

                    final rest = _validateRest(_restController.text);
                    if (rest == null) {
                      return;
                    }

                    final setL = SetLog(
                      reps: reps,
                      effort: _effort,
                    );
                    Navigator.pop(context, (setL, rest));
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
