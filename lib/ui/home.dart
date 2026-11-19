import 'package:material_ui/material_ui.dart';

import './exercises/widget.dart';
import './exercises/constructor/screen.dart';
import './workout/screen.dart';


class Home extends StatelessWidget {
  const Home({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ElevatedButton(
            child: Text("Start workout"),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(
                builder: (context) => const WorkoutScreen(),
              ),
            ),
          ),

          Row(
            children: [
              Text("Exercises"),
              IconButton(
                icon: Icon(Icons.add),
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (context) => const ExerciseConstructorScreen(),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: ExercisesWidget(),
          ),
        ],
      ),
    );
  }
}
