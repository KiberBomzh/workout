import 'package:material_ui/material_ui.dart';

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
                  children: [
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
