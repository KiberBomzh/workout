import 'package:material_ui/material_ui.dart';

import 'package:workout/ui/exercises/screen.dart';
import 'package:workout/ui/exercises/widget.dart';
import 'package:workout/ui/exercises/constructor/screen.dart';


class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .all(10),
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
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (context) => ExercisesScreen(
                    onPressed: (exercise) => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (context) => ExerciseConstructorScreen(exercise: exercise),
                      ),
                    ),
                  ),
                ),
              ),
              child: Padding(
                padding: const .all(5),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text("Exercises", style: Theme.of(context).textTheme.titleLarge),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(
                          builder: (context) => const ExerciseConstructorScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ExercisesWidget(
              onPressed: (exercise) => Navigator.push(context,
                MaterialPageRoute(
                  builder: (context) => ExerciseConstructorScreen(exercise: exercise),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
