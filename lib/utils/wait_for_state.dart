import 'dart:async';
import 'package:material_ui/material_ui.dart';


Timer? _timer;

void waitForState(GlobalKey<State<StatefulWidget>> key, VoidCallback? action) =>
  _timer = Timer.periodic(
    Duration(milliseconds: 100),
    (timer) {
      if (key.currentState == null) return;

      action?.call();
      _stopTimer();
    }
  );
void _stopTimer() {
  _timer?.cancel();
  _timer = null;
}
