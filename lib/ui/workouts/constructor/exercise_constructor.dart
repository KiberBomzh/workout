import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'package:workout/data/exercise.dart';
import 'package:workout/utils/text_field_with_buttons.dart';
import 'package:workout/utils/validators.dart';
import 'package:workout/utils/services/settings.dart';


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

  TextEditingController? _restController;

  @override
  void dispose() {
    _restController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<BehaviorSettingsProvider>();
    _restController ??= TextEditingController(text: settings.defaultRest.inSeconds.toString());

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
            child: TextFieldWithButtons(
              controller: _restController!,
              label: "Rest",
              validator: (v) => validateInt(v, min: 1),
              parser: int.tryParse,
              step: 15,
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
                  final r = int.tryParse(_restController!.text);
                  if (r == null) return;
                  final rest = Duration(seconds: r);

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
    String? title,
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
          if (title != null)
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
