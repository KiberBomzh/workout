import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:workout/objectbox.g.dart';
import 'package:provider/provider.dart';

import './constructor/screen.dart';
import 'package:workout/data/exercise.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/services/settings.dart';
import 'package:workout/utils/ask_before.dart';


class ExercisesWidget extends StatefulWidget {
  final Function(Exercise)? onPressed;

  const ExercisesWidget({
    super.key,
    this.onPressed,
  });

  @override
  State<ExercisesWidget> createState() => _ExercisesWidgetState();
}
class _ExercisesWidgetState extends State<ExercisesWidget> {
  final _listKey = GlobalKey();
  final _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  double _scrollVelocity = 0;

  static const double _maxSpeed = 15;
  static const double _speedRamp = 200;

  @override
  void dispose() {
    _stopAutoScroll();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleDragUpdate(Offset globalPosition) {
    final box = _listKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final local = box.globalToLocal(globalPosition);
    final height = box.size.height;

    if (local.dy < 0) {
      final overshoot = -local.dy;
      _scrollVelocity = -_maxSpeed * (overshoot / _speedRamp).clamp(0.0, 1.0);
      _startAutoScroll();
    } else if (local.dy > height) {
      final overshoot = local.dy - height;
      _scrollVelocity = _maxSpeed * (overshoot / _speedRamp).clamp(0.0, 1.0);
      _startAutoScroll();
    } else {
      _stopAutoScroll();
    }
  }

  void _startAutoScroll() {
    if (_autoScrollTimer != null) return;
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final newOffset = (pos.pixels + _scrollVelocity)
          .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      if ((newOffset - pos.pixels).abs() > 0.5) {
        _scrollController.jumpTo(newOffset);
      }
    });
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _scrollVelocity = 0;
  }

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

        return KeyedSubtree(
          key: _listKey,
          child: ListView.builder(
            controller: _scrollController,
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return Padding(
                padding: const .symmetric(vertical: 2.5),
                child: ExerciseItem(exercise,
                  onPressed: widget.onPressed,
                  onDragUpdate: _handleDragUpdate,
                  onDragEnd: _stopAutoScroll,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class ExerciseItem extends StatefulWidget {
  final Exercise exercise;
  final bool isChild;
  final Function(Exercise)? onPressed;
  final void Function(Offset)? onDragUpdate;
  final VoidCallback? onDragEnd;
  final bool expanded;

  const ExerciseItem(this.exercise, {
    super.key,
    this.onPressed,
    this.onDragUpdate,
    this.onDragEnd,
    this.isChild = false,
    this.expanded = true,
  });

  @override
  State<ExerciseItem> createState() => _ExerciseItemState();
}
class _ExerciseItemState extends State<ExerciseItem> {
  late bool _expanded = widget.expanded;
  late AppearanceSettingsProvider _appearanceSettings;

  @override
  Widget build(BuildContext context) {
    _appearanceSettings = context.watch();

    return DragTarget<Exercise>(
      onWillAcceptWithDetails: (details) {
        final exercise = details.data;
        final accepted = (exercise.id != widget.exercise.id);
        return accepted;
      },
      onAcceptWithDetails: (details) {
        final exercise = details.data;
        if (exercise.parent.target?.id == widget.exercise.id) {
          return;
        }
        exercise.parent.target = widget.exercise;
        Boxes.exercises.put(exercise);
      },
      builder: (context, candidateData, rejectedData) {
        final isActive = candidateData.isNotEmpty;
        final colorScheme = Theme.of(context).colorScheme;

        return LongPressDraggable<Exercise>(
          data: widget.exercise,
          onDragStarted: () {
            setState(() => _expanded = false);
          },
          onDragUpdate: (details) {
            widget.onDragUpdate?.call(details.globalPosition);
          },
          onDragEnd: (_) => widget.onDragEnd?.call(),
          onDraggableCanceled: (_, _) {
            widget.onDragEnd?.call();

            final exercise = widget.exercise;
            if (exercise.parent.target != null) {
              exercise.parent.target = null;
              Boxes.exercises.put(exercise);
            }
          },
          onDragCompleted: () => widget.onDragEnd?.call(),
          feedback: Material(
            color: colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: .circular(8),
            ),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: _buildExercise(),
            ),
          ),
          child: Material(
            clipBehavior: .antiAlias,
            type: (widget.isChild && !isActive)
              ? .transparency
              : .canvas,
            color: (isActive)
              ? colorScheme.primary.withAlpha(100)
              : colorScheme.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: .circular(8),
            ),
            child: _buildBody(),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return Column(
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
          mainAxisAlignment: .spaceBetween,
          children: [
            Flexible(
              fit: .tight,
              child: Text(widget.exercise.name,
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),

            Row(
              children: [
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
                    if (!widget.exercise.isUsed)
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
                          action: () {
                            if (widget.isChild && widget.exercise.children.isNotEmpty) {
                              for (final child in widget.exercise.children) {
                                child.parent.target = widget.exercise.parent.target;
                                Boxes.exercises.put(child);
                              }
                            }
                            Boxes.exercises.remove(widget.exercise.id);
                          },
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
          ],
        ),
      ),
    );
  }

  Widget _buildChildren() {
    final children = widget.exercise.children;
    if (children.isEmpty) {
      return const SizedBox();
    }

    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          CustomPaint(
            painter: TreePainter(
              color: Theme.of(context).colorScheme.outline,
              isLast: (i == (children.length - 1)),
              lineWidth: _appearanceSettings.exerciseTreeLineWidth,
            ),
            child: Padding(
              key: ValueKey(children[i].id),
              padding: const .only(left: 10),
              child: ExerciseItem(children[i],
                onPressed: widget.onPressed,
                onDragUpdate: widget.onDragUpdate,
                onDragEnd: widget.onDragEnd,
                isChild: true,
              ),
            ),
          ),
      ],
    );
  }
}

class TreePainter extends CustomPainter {
  final bool isLast;
  final Color color;
  final double lineWidth;

  const TreePainter({
    required this.color,
    this.lineWidth = 1,
    this.isLast = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth;

    final lineCenter = lineWidth / 2;
    final centerHeight = size.height / 2;

    final top = Offset(lineCenter, 0);
    final bottom = Offset(lineCenter, size.height);
    final center = Offset(lineCenter, centerHeight);

    final centerRight = Offset(10, centerHeight);
    final centerLeft = Offset(0, centerHeight);

    if (isLast) {
      canvas.drawLine(top, center, paint);
    } else {
      canvas.drawLine(top, bottom, paint);
    }

    canvas.drawLine(centerLeft, centerRight, paint);
  }

  @override
  bool shouldRepaint(TreePainter old) =>
    old.isLast != isLast ||
    old.color != color ||
    old.lineWidth != lineWidth;
}

