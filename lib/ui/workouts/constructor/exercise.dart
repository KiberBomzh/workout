import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/ask_before.dart';


class ExerciseWidget extends StatefulWidget {
  final AbstractExercise exercise;
  final Widget child;
  final Color color;
  final bool expanded;
  final bool expandable;
  final bool dismissable;
  final Widget? trailing;
  final Widget? dragHandle;
  final VoidCallback? onDelete;

  const ExerciseWidget({
    super.key,
    required this.exercise,
    required this.child,
    required this.color,
    this.expanded = false,
    this.expandable = true,
    this.dismissable = true,
    this.trailing,
    this.dragHandle,
    this.onDelete,
  }) : assert( !(expanded && !expandable) );

  @override
  State<ExerciseWidget> createState() => _ExerciseWidgetState();
}
class _ExerciseWidgetState extends State<ExerciseWidget> {
  late bool _expanded = widget.expanded;


  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Column(
      children: [
        Dismissible(
          key: ValueKey(widget.exercise),
          direction: widget.dismissable ? .horizontal : .none,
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
            onHorizontalDragStart: _expanded ? (_) {} : null,
            onHorizontalDragUpdate: _expanded ? (_) {} : null,
            onHorizontalDragEnd: _expanded ? (_) {} : null,
            onHorizontalDragCancel: _expanded ? () {} : null,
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
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildBody() {
    return Material(
      color: widget.color,
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
      ),
      child: InkWell(
        onTap: () {
          if (widget.expandable) {
            setState(() => _expanded = !_expanded);
          }
        },
        child: Padding(
          padding: const .all(20),
          child: Row(
            children: [
              Text(widget.exercise.exercise?.name ?? ''),
              const Spacer(),

              if (widget.trailing != null)
                widget.trailing!,

              if (widget.dragHandle != null)
                widget.dragHandle!,
            ],
          ),
        ),
      ),
    );
  }
}

