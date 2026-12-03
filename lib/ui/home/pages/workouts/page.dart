import 'package:material_ui/material_ui.dart';

import './day_workouts.dart';
import './workouts_calendar.dart';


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
      child: Column(
        children: [
          WorkoutsCalendar(
            date: _currentDate,
            onDateChanged: (newDate) => setState(() => _currentDate = newDate),
          ),

          const SizedBox(height: 10),

          DayWorkouts(
            date: _currentDate,
            onNeedResetDate: () => setState(() => _currentDate = DateTime.now()),
          ),
        ],
      ),
    );
  }
}
