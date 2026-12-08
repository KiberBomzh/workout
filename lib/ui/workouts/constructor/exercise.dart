import 'package:material_ui/material_ui.dart';

import './set_constructor.dart';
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
                        return SetConstructor(  
                          setLog: setL,
                          measures: widget.exercise.measures.map((i) => Measure.values[i]).toList(),
                          exerciseRest: widget.exercise.rest,
                        );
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
                      if (setL.reps != null)
                        Text("${setL.reps}"),

                      if (setL.weight != null)
                        Text("${setL.weight} kg"),

                      if (setL.distance != null)
                        Text("${setL.distance} m"),

                      if (setL.duration != null)
                        Text("${setL.duration} s"),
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
                      return SetConstructor(
                        measures: widget.exercise.measures.map((i) => Measure.values[i]).toList(),
                        exerciseRest: widget.exercise.rest,
                      );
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

