import 'package:material_ui/material_ui.dart';


class WorkoutsContainer extends StatelessWidget {
  final String headTitle;
  final VoidCallback? headOnTap;
  final List<Widget> headActions;
  final Widget child;

  const WorkoutsContainer({
    super.key,
    required this.headTitle,
    this.headOnTap,
    this.headActions = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
      ),
      child: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            clipBehavior: .antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: .circular(8),
            ),
            child: InkWell(
              onTap: headOnTap,
              child: Padding(
                padding: const .all(5),
                child: Row(
                  children: [
                    Text(headTitle, style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),

                    ...headActions,
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),
          child,
        ],
      ),
    );
  }
}
