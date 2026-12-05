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
      spacing: 10,
      children: [
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: "Name...",
          ),
        ),
        Expanded(
          child: TextField(
            controller: _descriptionController,
            maxLines: null,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Description...",
            ),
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
                    );
                    exercise.parent.target = widget.parent;
                  } else {
                    exercise = widget.exercise!;
                    exercise.name = _nameController.text;
                    exercise.description = _descriptionController.text;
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
