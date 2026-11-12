import 'package:material_ui/material_ui.dart';

import './exercises/widget.dart';


class Home extends StatelessWidget {
  const Home({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Exercises(),
      ),
    );
  }
}
