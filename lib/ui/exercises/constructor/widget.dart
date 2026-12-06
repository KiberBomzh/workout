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

  late final List<int> muscleGroups = widget.exercise?.muscles ?? widget.parent?.muscles ?? [];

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

              Container(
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
                      child: Text("Muscle groups",
                        style: TextStyle(fontWeight: .w300),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: Muscle.values.map((v) {
                        final selected = muscleGroups.contains(v.id);
                        return FilterChip(
                          label: Text(v.to_string()),
                          selected: selected,
                          onSelected: (value) => setState(() {
                            if (selected) {
                              muscleGroups.remove(v.id);
                            } else {
                              muscleGroups.add(v.id);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  ],
                ),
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
                      muscles: muscleGroups,
                    );
                    exercise.parent.target = widget.parent;
                  } else {
                    exercise = widget.exercise!;
                    exercise.name = _nameController.text;
                    exercise.description = _descriptionController.text;
                    exercise.muscles = muscleGroups;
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
}
