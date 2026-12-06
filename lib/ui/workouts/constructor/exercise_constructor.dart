import 'package:material_ui/material_ui.dart';


class ExerciseLogConstructor extends StatefulWidget {
  final VoidCallback onCancel;
  final Function(Measurements) onDone;

  const ExerciseLogConstructor({
    super.key,
    required this.onCancel,
    required this.onDone,
  });

  @override
  State<ExerciseLogConstructor> createState() => _ExerciseLogConstructorState();
}
class _ExerciseLogConstructorState extends State<ExerciseLogConstructor> {
  bool _reps = false;
  bool _weight = false;
  bool _distance = false;
  bool _duration = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const .all(10),
          margin: const .all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: .circular(8),
          ),
          child: Column(
            children: [
              Align(
                alignment: .centerRight,
                child: Text("Measures",
                  style: TextStyle(fontWeight: .w300),
                ),
              ),
              const SizedBox(height: 5),

              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  FilterChip(
                    label: Text("Reps"),
                    selected: _reps,
                    onSelected: (value) => setState(() => _reps = value),
                  ),
                  FilterChip(
                    label: Text("Weight"),
                    selected: _weight,
                    onSelected: (value) => setState(() => _weight = value),
                  ),
                  FilterChip(
                    label: Text("Distance"),
                    selected: _distance,
                    onSelected: (value) => setState(() => _distance = value),
                  ),
                  FilterChip(
                    label: Text("Duration"),
                    selected: _duration,
                    onSelected: (value) => setState(() => _duration = value),
                  ),
                ]
              ),
            ],
          ),
        ),

        const Spacer(),
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            TextButton(
              onPressed: widget.onCancel,
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () =>  widget.onDone(Measurements(
                reps: _reps,
                weight: _weight,
                distance: _distance,
                duration: _duration,
              )),
              child: Text("Done"),
            ),
          ],
        ),
      ],
    );
  }
}

class Measurements {
  final bool reps;
  final bool weight;
  final bool distance;
  final bool duration;

  const Measurements({
    required this.reps,
    required this.weight,
    required this.distance,
    required this.duration,
  });
}
