import 'package:material_ui/material_ui.dart';

import './screen.dart';
import 'package:workout/data/exercise.dart';


class ExerciseTemplateConstructor extends StatefulWidget {
  final Exercise exercise;
  final VoidCallback onCancel;
  final Function(ExerciseTemplate) onDone;

  const ExerciseTemplateConstructor({
    super.key,
    required this.exercise,
    required this.onCancel,
    required this.onDone,
  });

  @override
  State<ExerciseTemplateConstructor> createState() => _ExerciseTemplateConstructorState();
}
class _ExerciseTemplateConstructorState extends State<ExerciseTemplateConstructor> {
  bool _reps = false;
  bool _weight = false;
  bool _distance = false;
  bool _duration = false;

  late final TextEditingController _restController;
  String? _restErrorText;

  @override
  void initState() {
    super.initState();

    _restController = TextEditingController(text: defaultRest.inSeconds.toString());
  }

  @override
  void dispose() {
    _restController.dispose();
    super.dispose();
  }

  Duration? _validateRest(String value) {
    final v = int.tryParse(value);
    if (v == null) {
      setState(() => _restErrorText = "Rest value must be an integer!");
      return null;
    }
    if (v < 1) {
      setState(() => _restErrorText = "Reps value must be bigger than 0!");
      return null;
    }

    setState(() => _restErrorText = null);
    return Duration(seconds: v);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      width: double.infinity,
      margin: .only(
        bottom: MediaQuery.of(context).padding.bottom + MediaQuery.of(context).viewInsets.bottom,
      ),
      padding: .only(
        bottom: 5,
        top: 20,
        left: 10,
        right: 10,
      ),
      child: Column(
        spacing: 5,
        children: [
          _buildContainer(
            title: "Measures",
            child: Wrap(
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
              ],
            ),
          ),

          _buildContainer(
            title: "Rest",
            child: TextField(
              controller: _restController,
              keyboardType: .numberWithOptions(),
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Rest (in seconds)...",
                errorText: _restErrorText,
              ),
              onChanged: _validateRest,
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
                onPressed: () {
                  final rest = _validateRest(_restController.text);
                  if (rest == null) return;

                  final List<int> measures = [];
                  if (_reps) {
                    measures.add(Measure.reps.index);
                  }
                  if (_weight) {
                    measures.add(Measure.weight.index);
                  }
                  if (_distance) {
                    measures.add(Measure.distance.index);
                  }
                  if (_duration) {
                    measures.add(Measure.duration.index);
                  }
                  final exerciseTemplate = ExerciseTemplate.fromExercise(widget.exercise,
                    measures: measures,
                    rest: rest,
                  );

                  widget.onDone(exerciseTemplate);
                },
                child: Text("Done"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContainer({
    required String title,
    required Widget child,
  }) {
    return Container(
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
            child: Text(title,
              style: TextStyle(fontWeight: .w300),
            ),
          ),
          const SizedBox(height: 5),
          child,
        ]
      ),
    );
  }
}
