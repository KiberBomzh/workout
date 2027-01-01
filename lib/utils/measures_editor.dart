import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';


class MeasuresEditor extends StatefulWidget {
  final List<Measure> measures;

  const MeasuresEditor({
    super.key,
    required this.measures,
  });

  @override
  State<MeasuresEditor> createState() => _MeasuresEditorState();
}
class _MeasuresEditorState extends State<MeasuresEditor> {
  bool get _reps => widget.measures.contains(Measure.reps);
  set _reps(bool v) {
    if (v) {
      widget.measures.add(Measure.reps);
    } else {
      widget.measures.remove(Measure.reps);
    }
  }

  bool get _weight => widget.measures.contains(Measure.weight);
  set _weight(bool v) {
    if (v) {
      widget.measures.add(Measure.weight);
    } else {
      widget.measures.remove(Measure.weight);
    }
  }

  bool get _distance => widget.measures.contains(Measure.distance);
  set _distance(bool v) {
    if (v) {
      widget.measures.add(Measure.distance);
    } else {
      widget.measures.remove(Measure.distance);
    }
  }

  bool get _duration => widget.measures.contains(Measure.duration);
  set _duration(bool v) {
    if (v) {
      widget.measures.add(Measure.duration);
    } else {
      widget.measures.remove(Measure.duration);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Wrap(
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
    );
  }
}
