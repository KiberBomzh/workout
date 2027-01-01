import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:workout/utils/color_picker.dart';
import 'package:workout/utils/number_dialog.dart';
import 'package:workout/utils/validators.dart';
import 'package:workout/utils/services/settings.dart';
import './database.dart';


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .all(10),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: .circular(8),
        clipBehavior: .antiAlias,
        child: Padding(
          padding: const .all(5),
          child: Column(
            children: [
              Container(
                padding: const .all(15),
                width: double.infinity,
                child: Text("Settings", style: Theme.of(context).textTheme.titleLarge),
              ),

              Expanded(
                child: ListView(
                  padding: const .symmetric(horizontal: 5),
                  children: [
                    const AppearanceSettings(),
                    const BehaviorSettings(),

                    Container(
                      margin: const .only(top: 20),
                      padding: const .all(15),
                      width: double.infinity,
                      child: Text("Other", style: Theme.of(context).textTheme.titleMedium),
                    ),
                    ListTile(
                      title: Text("Database"),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(8),
                      ),
                      tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                          builder: (context) => const Database(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppearanceSettings extends StatelessWidget {
  const AppearanceSettings({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppearanceSettingsProvider>();

    return Column(
      children: [
        Container(
          margin: const .only(top: 20),
          padding: const .all(15),
          width: double.infinity,
          child: Text("Appearance", style: Theme.of(context).textTheme.titleMedium),
        ),

        Column(
          spacing: 10,
          children: [
            ListTile(
              title: Text("Theme"),
              subtitle: SegmentedButton<ThemeMode>(
                selected: { settings.theme },
                onSelectionChanged: (newSelection) {
                  settings.theme = newSelection.first;
                },
                segments: [
                  ButtonSegment(
                    label: Text("Light"),
                    value: ThemeMode.light,
                  ),
                  ButtonSegment(
                    label: Text("System"),
                    value: ThemeMode.system,
                  ),
                  ButtonSegment(
                    label: Text("Dark"),
                    value: ThemeMode.dark,
                  ),
                ],
              ),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            ),

            ListTile(
              title: Text("Accent"),
              subtitle: Text("Accent color for the app"),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              trailing: Ink(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: .circle,
                  color: settings.accent,
                ),
              ),
              onTap: () async {
                final result = await ColorPickerDialog.show(
                  context: context,
                  initialColor: settings.accent,
                );
                if (result == null) return;

                settings.accent = result;
              },
            ),

            ListTile(
              title: Text("Day radius"),
              subtitle: Text("Border radius for calendar day"),
              trailing: Text(settings.calendarDayRadius.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Day radius",
                  initialNumber: settings.calendarDayRadius,
                  validator: (val) => validateDouble(val, min: 0, max: 100),
                  parser: double.tryParse,
                );
                if (result == null) return;
                if (result is! double) return;

                settings.calendarDayRadius = result;
              },
            ),

            ListTile(
              title: Text("Line width"),
              subtitle: Text("Line width for exercise tree"),
              trailing: Text(settings.exerciseTreeLineWidth.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Line width",
                  initialNumber: settings.exerciseTreeLineWidth,
                  validator: (val) => validateDouble(val, min: 0, max: 5),
                  parser: double.tryParse,
                );
                if (result == null) return;
                if (result is! double) return;

                settings.exerciseTreeLineWidth = result;
              },
            ),
          ],
        ),
      ],
    );
  }
}

class BehaviorSettings extends StatelessWidget {
  const BehaviorSettings({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<BehaviorSettingsProvider>();

    return Column(
      children: [
        Container(
          margin: const .only(top: 20),
          padding: const .all(15),
          width: double.infinity,
          child: Text("Behavior", style: Theme.of(context).textTheme.titleMedium),
        ),

        Column(
          spacing: 10,
          children: [
            ListTile(
              title: Text("Show old sets as unfinished"),
              subtitle: Text("Show sets from workouts before as unfinished in current workout"),
              trailing: Switch(
                value: settings.showOldSetsAsUnfinished,
                onChanged: (v) => settings.showOldSetsAsUnfinished = v,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () {},
            ),

            ListTile(
              title: Text("Default rest"),
              subtitle: Text("Default rest after finished set, in seconds"),
              trailing: Text(settings.defaultRest.inSeconds.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Default rest",
                  initialNumber: settings.defaultRest.inSeconds,
                  validator: (val) => validateInt(val, min: 0),
                  parser: int.tryParse,
                );
                if (result == null) return;
                if (result is! int) return;

                settings.defaultRest = Duration(seconds: result);
              },
            ),

            ListTile(
              title: Text("Button's tick"),
              subtitle: Text("Tick for + and - buttons, in milliseconds"),
              trailing: Text(settings.textFieldButtonTickDuration.inMilliseconds.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Button's tick",
                  initialNumber: settings.textFieldButtonTickDuration.inMilliseconds,
                  validator: (val) => validateInt(val, min: 0),
                  parser: int.tryParse,
                );
                if (result == null) return;
                if (result is! int) return;

                settings.textFieldButtonTickDuration = Duration(milliseconds: result);
              },
            ),

            ListTile(
              title: Text("Open timer"),
              subtitle: Text("Open timer after finished set"),
              trailing: Switch(
                value: settings.openTimerAfterFinishedSet,
                onChanged: (v) => settings.openTimerAfterFinishedSet = v,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () {},
            ),

            ListTile(
              title: Text("Rest step"),
              subtitle: Text("Step for buttons + and - in rest field"),
              trailing: Text(settings.restStep.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Rest step",
                  initialNumber: settings.restStep,
                  validator: (val) => validateInt(val, min: 1),
                  parser: int.tryParse,
                );
                if (result == null) return;
                if (result is! int) return;

                settings.restStep = result;
              },
            ),

            ListTile(
              title: Text("Reps step"),
              subtitle: Text("Step for buttons + and - in reps field"),
              trailing: Text(settings.repsStep.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Reps step",
                  initialNumber: settings.repsStep,
                  validator: (val) => validateInt(val, min: 1),
                  parser: int.tryParse,
                );
                if (result == null) return;
                if (result is! int) return;

                settings.repsStep = result;
              },
            ),

            ListTile(
              title: Text("Weight step"),
              subtitle: Text("Step for buttons + and - in weight field"),
              trailing: Text(settings.weightStep.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Weight step",
                  initialNumber: settings.weightStep,
                  validator: (val) => validateDouble(val, min: 0.001),
                  parser: double.tryParse,
                );
                if (result == null) return;
                if (result is! double) return;

                settings.weightStep = result;
              },
            ),

            ListTile(
              title: Text("Duration step"),
              subtitle: Text("Step for buttons + and - in duration field"),
              trailing: Text(settings.durationStep.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Duration step",
                  initialNumber: settings.durationStep,
                  validator: (val) => validateInt(val, min: 1),
                  parser: int.tryParse,
                );
                if (result == null) return;
                if (result is! int) return;

                settings.durationStep = result;
              },
            ),

            ListTile(
              title: Text("Distance step"),
              subtitle: Text("Step for buttons + and - in distance field"),
              trailing: Text(settings.distanceStep.toString()),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              onTap: () async {
                final result = await NumberDialog.show(
                  context: context,
                  title: "Distance step",
                  initialNumber: settings.distanceStep,
                  validator: (val) => validateDouble(val, min: 0.001),
                  parser: double.tryParse,
                );
                if (result == null) return;
                if (result is! double) return;

                settings.distanceStep = result;
              },
            ),
          ],
        ),
      ],
    );
  }
}
