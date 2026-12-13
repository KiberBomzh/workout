import 'package:material_ui/material_ui.dart';

import './set_constructor.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';
import 'package:workout/utils/ask_before.dart';


class ExerciseTemplateWidget extends StatefulWidget {
  final ExerciseTemplate exercise;
  final bool isCurrent;
  final bool isFinished;
  final bool isExpanded;
  final bool isTemplate;
  final bool fromExisting;
  final Function(List<SetTemplate>)? onFinish;
  final VoidCallback? onDelete;
  final Function(Duration)? onAddNewSet;
  final Widget? dragHandle;

  const ExerciseTemplateWidget({
    super.key,
    required this.exercise,
    this.isCurrent = false,
    this.isFinished = false,
    this.isTemplate = false,
    this.fromExisting = false,
    this.onFinish,
    this.onDelete,
    this.onAddNewSet,
    this.dragHandle,
  }) :
    assert( !(isCurrent && isFinished) ),
    assert( !(isTemplate && fromExisting) ),
    isExpanded = isCurrent;

  @override
  State<ExerciseTemplateWidget> createState() => _ExerciseTemplateWidgetState();
}
class _ExerciseTemplateWidgetState extends State<ExerciseTemplateWidget> {
  late bool _expanded;
  final List<SetTemplate> _finished = [];
  final List<SetTemplate> _unfinished = [];

  bool get _canModify => widget.isCurrent || widget.isTemplate;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isExpanded;
    if (widget.fromExisting) {
      _unfinished.addAll(widget.exercise.sets);
    } else {
      _finished.addAll(widget.exercise.sets);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Column(
      children: [
        Dismissible(
          key: ValueKey(widget.exercise),
          onDismissed: (direction) => widget.onDelete?.call(),
          confirmDismiss: (direction) async {
            bool dismiss = false;
            await askBefore(
              context: context,
              action: () => dismiss = true,
            );
            return dismiss;
          },
          child: GestureDetector(
            onHorizontalDragStart: _expanded || !_canModify ? (_) {} : null,
            onHorizontalDragUpdate: _expanded || !_canModify ? (_) {} : null,
            onHorizontalDragEnd: _expanded || !_canModify ? (_) {} : null,
            onHorizontalDragCancel: _expanded || !_canModify ? () {} : null,
            child: _buildBody(),
          ),
        ),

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
        onTap: () {
          if (_unfinished.isNotEmpty || _finished.isNotEmpty || _canModify) {
            setState(() => _expanded = !_expanded);
          }
        },
        child: Padding(
          padding: const .all(20),
          child: Row(
            children: [
              Text(widget.exercise.exercise?.name ?? ''),
              const Spacer(),

              if (widget.isCurrent)
                IconButton(
                  icon: const Icon(Icons.done),
                  onPressed: (_finished.isNotEmpty)
                    ? () => askBefore(
                        context: context,
                        action: () {
                          widget.onFinish?.call(_finished);
                        },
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
          ..._finished.asMap().entries.map<Widget>((entry) {
            final index = entry.key;
            final setTemplate = entry.value;

            return Dismissible(
              key: ValueKey(setTemplate),
              direction: _canModify ? .horizontal : .none,
              onDismissed: (direction) => setState(() {
                _finished.removeAt(index);
                if (!widget.fromExisting && widget.isTemplate) {
                  widget.exercise.sets.removeAt(index);
                  if (widget.exercise.removedSets == null) {
                    widget.exercise.removedSets = [];
                  }
                  widget.exercise.removedSets!.add(setTemplate.id);
                }
              }),
              confirmDismiss: (direction) async {
                bool dismiss = false;
                await askBefore(
                  context: context,
                  action: () => dismiss = true,
                );
                return dismiss;
              },
              child: SetTemplateWidget(
                setTemplate: setTemplate,
                index: (index + 1).toString(),
                onTap: (_canModify)
                  ? () async {
                    final maybe = await showModalBottomSheet<SetTemplate?>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) { 
                        return SetConstructor(  
                          setTemplate: setTemplate,
                          measures: widget.exercise.measures.map((i) => Measure.values[i]).toList(),
                          exerciseRest: widget.exercise.rest,
                        );
                      },
                    );
                      
                    if (maybe != null) {
                      final setTemplate = maybe;
                      setState(() {
                        _finished.removeAt(index);
                        _finished.insert(index, setTemplate);
                        if (!widget.fromExisting && widget.isTemplate) {
                          final removed = widget.exercise.sets.removeAt(index);
                          setTemplate.id = removed.id;
                          widget.exercise.sets.insert(index, setTemplate);
                        }
                      });
                    }
                  } : () {},
              ),
            );
          }),

          ..._unfinished.asMap().entries.map<Widget>((entry) {
            final index = entry.key;
            final setTemplate = entry.value;

            return SetTemplateWidget(
              setTemplate: setTemplate,
              index: (index + _finished.length + 1).toString(),
              unfinished: true,
              onTap: (_canModify)
                ? () async {
                  final maybe = await showModalBottomSheet<SetTemplate?>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) { 
                      return SetConstructor(  
                        setTemplate: setTemplate,
                        measures: widget.exercise.measures.map((i) => Measure.values[i]).toList(),
                        exerciseRest: widget.exercise.rest,
                      );
                    },
                  );
                    
                  if (maybe != null) {
                    final setTemplate = maybe;
                    setState(() {
                      _unfinished.removeAt(0);
                      _finished.add(setTemplate);
                    });
                    widget.onAddNewSet?.call(setTemplate.rest!);
                  }
                }
                : () {},
            );
          }),

          if ( _canModify && _unfinished.isEmpty)
            Padding(
              padding: const .only(top: 10),
              child: InkWell(
                borderRadius: .circular(8),
                onTap: () async {
                  final maybe = await showModalBottomSheet<SetTemplate?>(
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
                    final setTemplate = maybe;
                    setState(() => _finished.add(setTemplate));
                    if (!widget.fromExisting && widget.isTemplate) {
                      widget.exercise.sets.add(setTemplate);
                    }
                    widget.onAddNewSet?.call(setTemplate.rest!);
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

class SetTemplateWidget extends StatelessWidget {
  final SetTemplate setTemplate;
  final String index;
  final bool unfinished;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const SetTemplateWidget({
    super.key,
    required this.setTemplate,
    required this.index,
    this.unfinished = false,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: (unfinished)
        ? Theme.of(context).colorScheme.outline
        : null,
    );

    return SizedBox(
      width: double.infinity,
      child: InkWell(
        borderRadius: .circular(8),
        onTap: onTap,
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
                      color: setTemplate.effort?.getColor() ?? Theme.of(context).colorScheme.secondary,
                    )
                  ),
                ),
                child: Text(index, style: style),
              ),
              if (setTemplate.reps != null)
                Text("${setTemplate.reps}", style: style),

              if (setTemplate.weight != null)
                Text("${setTemplate.weight} kg", style: style),

              if (setTemplate.distance != null)
                Text("${setTemplate.distance} m", style: style),

              if (setTemplate.duration != null)
                Text("${setTemplate.duration} s", style: style),
            ],
          ),
        ),
      ),
    );
  }
}
