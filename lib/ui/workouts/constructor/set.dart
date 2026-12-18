import 'package:material_ui/material_ui.dart';

import 'package:workout/data/set.dart';


class SetWidget extends StatelessWidget {
  final AbstractSet set;
  final String index;
  final Color foregroundColor;
  final VoidCallback? onTap;

  const SetWidget({
    super.key,
    required this.set,
    required this.index,
    required this.foregroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: foregroundColor);

    return SizedBox(
      width: double.infinity,
      child: InkWell(
        borderRadius: .circular(8),
        onTap: onTap,
        child: Padding(
          padding: const .all(10),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Container(
                padding: const .only(right: 3),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      width: 5,
                      color: set.effort?.getColor() ?? Theme.of(context).colorScheme.secondary,
                    )
                  ),
                ),
                child: Text(index, style: style),
              ),
              if (set.reps != null)
                Text("${set.reps}", style: style),

              if (set.weight != null)
                Text("${set.weight} kg", style: style),

              if (set.distance != null)
                Text("${set.distance} m", style: style),

              if (set.duration != null)
                Text("${set.duration} s", style: style),
            ],
          ),
        ),
      ),
    );
  }
}
