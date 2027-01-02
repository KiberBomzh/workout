import 'package:material_ui/material_ui.dart';

import 'package:workout/data/settings.dart';
import 'package:workout/utils/services/store.dart';


class AppearanceSettingsProvider extends ChangeNotifier {
  late AppearanceSettings _settings;

  ThemeMode get theme => _settings.theme;
  set theme(ThemeMode value) {
    _settings.theme = value;
    _onChange();
  }

  Color get accent => _settings.accent;
  set accent(Color value) {
    _settings.accent = value;
    _onChange();
  }

  double get calendarDayRadius => _settings.calendarDayRadius;
  set calendarDayRadius(double value) {
    _settings.calendarDayRadius = value;
    _onChange();
  }

  double get exerciseTreeLineWidth => _settings.exerciseTreeLineWidth;
  set exerciseTreeLineWidth(double value) {
    _settings.exerciseTreeLineWidth = value;
    _onChange();
  }

  bool get amoled => _settings.amoled;
  set amoled(bool value) {
    _settings.amoled = value;
    _onChange();
  }


  AppearanceSettingsProvider._create();
  static Future<AppearanceSettingsProvider> create() async {
    final p = AppearanceSettingsProvider._create();
    await p._loadSettings();
    return p;
  }

  Future<void> _loadSettings() async {
    await _loadFromDb();
    notifyListeners();
  }
  Future<void> _onChange() async {
    await _saveToDb();
    notifyListeners();
  }

  Future<void> _loadFromDb() async {
    final s = await Boxes.appearanceSettings.getAsync(1);
    if (s == null) {
      _settings = AppearanceSettings();
      await _saveToDb();
      _settings = (await Boxes.appearanceSettings.getAsync(1))!;
    } else {
      _settings = s;
    }
  }
  Future<void> _saveToDb() async {
    await Boxes.appearanceSettings.putAsync(_settings);
  }
}

class BehaviorSettingsProvider extends ChangeNotifier {
  late BehaviorSettings _settings;

  bool get showOldSetsAsUnfinished => _settings.showOldSetsAsUnfinished;
  set showOldSetsAsUnfinished(bool value) {
    _settings.showOldSetsAsUnfinished = value;
    _onChange();
  }

  Duration get defaultRest => _settings.defaultRest;
  set defaultRest(Duration value) {
    _settings.defaultRest = value;
    _onChange();
  }

  Duration get textFieldButtonTickDuration => _settings.textFieldButtonTickDuration;
  set textFieldButtonTickDuration(Duration value) {
    _settings.textFieldButtonTickDuration = value;
    _onChange();
  }

  bool get openTimerAfterFinishedSet => _settings.openTimerAfterFinishedSet;
  set openTimerAfterFinishedSet(bool value) {
    _settings.openTimerAfterFinishedSet = value;
    _onChange();
  }

  int get restStep => _settings.restStep;
  set restStep(int value) {
    _settings.restStep = value;
    _onChange();
  }

  int get repsStep => _settings.repsStep;
  set repsStep(int value) {
    _settings.repsStep = value;
    _onChange();
  }

  double get weightStep => _settings.weightStep;
  set weightStep(double value) {
    _settings.weightStep = value;
    _onChange();
  }

  int get durationStep => _settings.durationStep;
  set durationStep(int value) {
    _settings.durationStep = value;
    _onChange();
  }

  double get distanceStep => _settings.distanceStep;
  set distanceStep(double value) {
    _settings.distanceStep = value;
    _onChange();
  }


  BehaviorSettingsProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    _loadFromDb();
    notifyListeners();
  }
  void _onChange() {
    _saveToDb();
    notifyListeners();
  }

  void _loadFromDb() {
    final s = Boxes.behaviorSettings.get(1);
    if (s == null) {
      _settings = BehaviorSettings();
      _saveToDb();
      _settings = Boxes.behaviorSettings.get(1)!;
    } else {
      _settings = s;
    }
  }
  void _saveToDb() {
    Boxes.behaviorSettings.put(_settings);
  }
}
