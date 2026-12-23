import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:workout/ui/home/screen.dart';
import 'package:workout/utils/services/store.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await initStore();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = Colors.blue;

    return MaterialApp(
      title: 'Workout',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          brightness: .light,
          seedColor: accent,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          brightness: .dark,
          seedColor: accent,
        ),
      ),
      home: Home(),
    );
  }
}

