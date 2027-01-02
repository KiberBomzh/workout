import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:workout/ui/home/screen.dart';
import 'package:workout/utils/services/store.dart';
import 'package:workout/utils/services/settings.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await initStore();
  final appearanceSettings = await AppearanceSettingsProvider.create();
  final behaviorSettings = BehaviorSettingsProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => appearanceSettings),
        ChangeNotifierProvider(create: (_) => behaviorSettings),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = context.watch<AppearanceSettingsProvider>();
    final dark = ColorScheme.fromSeed(
      brightness: .dark,
      seedColor: appearance.accent,
    );
    final amoled = dark.copyWith(
      surface: Color(0xFF000000),
      surfaceContainerLow: Color(0xFF0f0f0f),
      surfaceContainer: Color(0xFF151515),
      surfaceContainerHigh: Color(0xFF222222),
      surfaceContainerHighest: Color(0xFF333333),
    );

    return MaterialApp(
      title: 'Workout',
      themeMode: appearance.theme,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          brightness: .light,
          seedColor: appearance.accent,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: appearance.amoled ? amoled : dark,
      ),
      home: Home(),
    );
  }
}

