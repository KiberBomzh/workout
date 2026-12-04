import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';

import './constructor/screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/ask_before.dart';


class ExercisesWidget extends StatelessWidget {
  final Function(Exercise)? onPressed;

  const ExercisesWidget({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Exercise>>(
      stream: Boxes.exercises.query(Exercise_.parent.equals(0))
        .watch(triggerImmediately: true)
        .map((query) => query.find()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final exercises = snapshot.data!;

        if (exercises.isEmpty) {
          return Center(
            child: Text("There's nothing here..."),
          );
        }

        return ListView.builder(
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            final exercise = exercises[index];
            return ExerciseItem(exercise,
              onPressed: onPressed,
            );
          },
        );
      },
    );
  }
}

class ExerciseItem extends StatefulWidget {
  final Exercise exercise;
  final bool isChild;
  final Function(Exercise)? onPressed;

  const ExerciseItem(this.exercise, {
    super.key,
    this.onPressed,
    this.isChild = false,
  });

  @override
  State<ExerciseItem> createState() => _ExerciseItemState();
}
class _ExerciseItemState extends State<ExerciseItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Padding(
      padding: const .symmetric(vertical: 2.5),
      child: Material(
        clipBehavior: .antiAlias,
        type: (widget.isChild)
          ? .transparency
          : .canvas,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(8),
        ),
        child: Column(
          children: [
            _buildExercise(),

            Padding(
              padding: const .only(left: 10),
              child: ClipRect(
                child: AnimatedAlign(
                  duration: duration,
                  curve: Curves.easeInOut,
                  alignment: .topCenter,
                  heightFactor: _expanded ? 1.0 : 0.0,
                  child: _buildChildren(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExercise() {
    return InkWell(
      borderRadius: .circular(8),
      onTap: (widget.onPressed == null)
        ? null
        : () => widget.onPressed?.call(widget.exercise),
      child: Padding(
        padding: const .all(5),
        child: Row(
          children: [
            Text(widget.exercise.name),
            const Spacer(),

            if (widget.exercise.children.isNotEmpty)
              IconButton(
                icon: Icon( (_expanded)
                  ? Icons.expand_less
                  : Icons.expand_more
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
              ),

            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              offset: const Offset(0, 40),
              tooltip: '',
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Text("Delete"),
                ),
                const PopupMenuItem(
                  value: 'add',
                  child: Text("Add child"),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case ('delete'):
                    askBefore(
                      context: context,
                      action: () => Boxes.exercises.remove(widget.exercise.id),
                    );
                    break;
                  case ('add'):
                    Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => ExerciseConstructorScreen(parent: widget.exercise),
                      ),
                    );
                    break;
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildren() {
    return Column(
      children: widget.exercise.children.map((exercise) {
        return ExerciseItem(exercise,
          onPressed: widget.onPressed,
          isChild: true,
        );
      }).toList(),
    );
  }
}
