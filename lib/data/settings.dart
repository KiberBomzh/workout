import 'package:material_ui/material_ui.dart';
import 'package:objectbox/objectbox.dart';


@Entity()
class AppearanceSettings {
  @Id()
  int id;


  @Transient()
  ThemeMode theme;
  int get dbTheme => theme.index;
  set dbTheme(int index) => theme = ThemeMode.values[index];

  @Transient()
  Color accent;
  int get dbAccent => accent.toARGB32();
  set dbAccent(int value) => accent = Color(value);

  double calendarDayRadius;

  double exerciseTreeLineWidth;

  bool amoled;


  AppearanceSettings({
    this.id = 0,
    this.theme = ThemeMode.system,
    this.accent = Colors.blue,
    this.calendarDayRadius = 15,
    this.exerciseTreeLineWidth = 1,
    this.amoled = false,
  });
}

@Entity()
class BehaviorSettings {
  @Id()
  int id;

  bool showOldSetsAsUnfinished;

  @Transient()
  Duration defaultRest;
  int get dbDefaultRest => defaultRest.inSeconds;
  set dbDefaultRest(int seconds) => defaultRest = Duration(seconds: seconds);

  @Transient()
  Duration textFieldButtonTickDuration;
  int get dbTextFieldButtonTickDuration => textFieldButtonTickDuration.inMilliseconds;
  set dbTextFieldButtonTickDuration(int milliseconds) => textFieldButtonTickDuration = Duration(milliseconds: milliseconds);

  bool openTimerAfterFinishedSet;

  int restStep;

  int repsStep;

  double weightStep;

  int durationStep;

  double distanceStep;


  BehaviorSettings({
    this.id = 0,
    this.showOldSetsAsUnfinished = true,
    this.defaultRest = const Duration(minutes: 2),
    this.textFieldButtonTickDuration = const Duration(milliseconds: 150),
    this.openTimerAfterFinishedSet = true,
    this.restStep = 15,
    this.repsStep = 1,
    this.weightStep = 0.5,
    this.durationStep = 3,
    this.distanceStep = 1.0,
  });
}
