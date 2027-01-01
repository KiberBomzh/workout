import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/measures_editor.dart';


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

  final List<int> _primaryMuscles = [];
  final List<int> _secondaryMuscles = [];
  final List<Measure> _measures = [];

  @override
  void initState() {
    super.initState();

    _primaryMuscles.addAll(
      widget.exercise?.primaryMuscles ?? widget.parent?.primaryMuscles ?? []
    );

    _secondaryMuscles.addAll(
      widget.exercise?.secondaryMuscles ?? widget.parent?.secondaryMuscles ?? []
    );

    _measures.addAll(
      widget.exercise?.measures ?? widget.parent?.measures ?? []
    );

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
              _inContainer(
                title: "Measures",
                child: MeasuresEditor(measures: _measures),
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
                      measures: _measures,
                    );
                    exercise.parent.target = widget.parent;
                  } else {
                    exercise = widget.exercise!;
                    exercise.name = _nameController.text;
                    exercise.description = _descriptionController.text;
                    exercise.primaryMuscles = _primaryMuscles;
                    exercise.secondaryMuscles = _secondaryMuscles;
                    exercise.measures = _measures;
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
  }) => _inContainer(
    title: title,
    child: Wrap(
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
  );

  Widget _inContainer({
    required String title,
    required Widget child,
  }) => Container(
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
        child,
      ],
    ),
  );
}
