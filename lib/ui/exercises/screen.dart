import 'package:material_ui/material_ui.dart';

import 'package:workout/data/exercise.dart';

import './widget.dart';
import './constructor/screen.dart';


class ExercisesScreen extends StatelessWidget {
  final Function(Exercise)? onPressed;
  
  const ExercisesScreen({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Exercises"),
        actions: [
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
      body: SafeArea(
        child: Padding(
          padding: const .all(10),
          child: ExercisesWidget(onPressed: onPressed),
        ),
      ),
    );
  }
}
