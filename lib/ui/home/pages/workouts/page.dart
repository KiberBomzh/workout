import 'package:material_ui/material_ui.dart';

import './day_workouts.dart';
import './workouts_calendar.dart';
import './workout_templates.dart';


class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key});

  @override
  State<WorkoutsPage> createState() => _WorkoutsPageState();
}
class _WorkoutsPageState extends State<WorkoutsPage> {
  DateTime _currentDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: .all(10),
      child: Column(
        spacing: 10,
        children: [
          WorkoutsCalendar(
            date: _currentDate,
            onDateChanged: (newDate) => setState(() => _currentDate = newDate),
          ),

          DayWorkouts(
            date: _currentDate,
            onNeedResetDate: () => setState(() => _currentDate = DateTime.now()),
          ),

          const WorkoutTemplates(),
        ],
      ),
    );
  }
}
