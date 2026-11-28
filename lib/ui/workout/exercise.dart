import 'package:material_ui/material_ui.dart';

import './screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/data/set.dart';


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
                  onPressed: (widget.exercise.sets.isNotEmpty)
                    ? widget.onFinish
                    : null,
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  icon: const Icon(Icons.done),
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
                    final maybeSet = await showModalBottomSheet<SetLog?>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) { 
                        return SetConstructor(setLog: setL);
                      },
                    );
                      
                    if (maybeSet != null) {
                      setState(() {
                        widget.exercise.sets.removeAt(index);
                        widget.exercise.sets.insert(index, maybeSet);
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
                              width: 3,
                              color: Theme.of(context).colorScheme.secondary,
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

                  widget.onAddNewSet?.call(defaultRest);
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
  late final FocusNode _focusNode;
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _controller = TextEditingController(text: widget.setLog?.reps.toString());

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
