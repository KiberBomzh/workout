import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';


class ExerciseConstructor extends StatefulWidget {
  final VoidCallback? onCancel;
  final Function(Exercise exercise)? onDone;

  const ExerciseConstructor({
    super.key,
    required this.onCancel,
    required this.onDone,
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
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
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
                : () => widget.onDone?.call(
                  Exercise(
                    name: _nameController.text,
                    description: _descriptionController.text,
                  ),
                ),
              child: Text("Done"),
            ),
          ],
        ),
      ],
    );
  }
}
