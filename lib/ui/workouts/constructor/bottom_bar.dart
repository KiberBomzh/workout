import 'package:material_ui/material_ui.dart';


class WorkoutBottomBar extends StatelessWidget {
  final List<Widget> children;

  const WorkoutBottomBar({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(10),
      width: double.infinity,
      // height: 60,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: Row(children: children),
    );
  }
}
