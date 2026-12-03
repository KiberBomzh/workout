import 'package:material_ui/material_ui.dart';

import './pages/workouts/page.dart';
import './pages/exercises_page.dart';
import './pages/settings_page.dart';


class Home extends StatefulWidget {
  const Home({
    super.key,
  });

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int _currentPageIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: [
          ExercisesPage(),
          WorkoutsPage(),
          SettingsPage(),
        ][_currentPageIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentPageIndex,
        onDestinationSelected: (index) => setState(() => _currentPageIndex = index),
        destinations: [
          NavigationDestination(
            label: "Exercises",
            icon: Icon(Icons.book),
          ),
          NavigationDestination(
            label: "Workouts",
            icon: Icon(Icons.fitness_center),
          ),
          NavigationDestination(
            label: "Settings",
            icon: Icon(Icons.settings),
          ),
        ],
      ),
    );
  }
}
