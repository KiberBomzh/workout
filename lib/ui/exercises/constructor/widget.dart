import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';


class ExerciseConstructor extends StatefulWidget {
  final Exercise? exercise;
  final Exercise? parent;
  final VoidCallback? onCancel;
  final Function(Exercise exercise)? onDone;

  const ExerciseConstructor({
    super.key,
    required this.onCancel,
    required this.onDone,
    this.exercise,
    this.parent,
  });

  @override
  State<ExerciseConstructor> createState() => _ExerciseConstructorState();
}

class _ExerciseConstructorState extends State<ExerciseConstructor> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late final List<int> _primaryMuscles = widget.exercise?.primaryMuscles ?? widget.parent?.primaryMuscles ?? [];
  late final List<int> _secondaryMuscles = widget.exercise?.secondaryMuscles ?? widget.parent?.secondaryMuscles ?? [];

  @override
  void initState() {
    super.initState();

    final name = widget.exercise?.name ?? widget.parent?.name;
    final description = widget.exercise?.description ?? widget.parent?.description;
    _nameController = TextEditingController(text: name);
    _descriptionController = TextEditingController(text: description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .spaceBetween,
      children: [
        Expanded(
          child: ListView(
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Name...",
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _descriptionController,
                maxLines: null,
                // expands: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Description...",
                ),
              ),
              const SizedBox(height: 10),

              _buildMuscleGroup(
                title: "Primary muscle groups",
                selected: (group) => _primaryMuscles.contains(group.index),
                onSelected: (group, value) => setState(() {
                  if (value) {
                    if (_secondaryMuscles.contains(group.index)) {
                      _secondaryMuscles.remove(group.index);
                    }
                    _primaryMuscles.add(group.index);
                  } else {
                    _primaryMuscles.remove(group.index);
                  }
                }),
              ),
              _buildMuscleGroup(
                title: "Secondary muscle groups",
                selected: (group) => _secondaryMuscles.contains(group.index),
                onSelected: (group, value) => setState(() {
                  if (value) {
                    if (_primaryMuscles.contains(group.index)) {
                      _primaryMuscles.remove(group.index);
                    }
                    _secondaryMuscles.add(group.index);
                  } else {
                    _secondaryMuscles.remove(group.index);
                  }
                }),
              ),
            ],
          ),
        ),

        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            TextButton(
              onPressed: widget.onCancel,
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: (widget.onDone == null)
                ? null
                : () {
                  final Exercise exercise;
                  if (widget.exercise == null) {
                    exercise = Exercise(
                      name: _nameController.text,
                      description: _descriptionController.text,
                      primaryMuscles: _primaryMuscles,
                      secondaryMuscles: _secondaryMuscles,
                    );
                    exercise.parent.target = widget.parent;
                  } else {
                    exercise = widget.exercise!;
                    exercise.name = _nameController.text;
                    exercise.description = _descriptionController.text;
                    exercise.primaryMuscles = _primaryMuscles;
                    exercise.secondaryMuscles = _secondaryMuscles;
                  }

                  widget.onDone?.call(exercise);
                },
              child: Text("Done"),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMuscleGroup({
    required String title,
    required bool Function(Muscle) selected,
    required Function(Muscle, bool) onSelected,
  }) {
    return Container(
      padding: const .all(10),
      margin: const .all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Align(
            alignment: .centerRight,
            child: Text(title,
              style: TextStyle(fontWeight: .w300),
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: Muscle.values.map((v) {
              return FilterChip(
                label: Text(v.to_string()),
                selected: selected(v),
                onSelected: (value) => onSelected(v, value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
