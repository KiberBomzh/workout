import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:workout/objectbox.g.dart';


late final Store store;

Future<void> initStore() async {
  late final Directory dir;
  if (Platform.isLinux) { // Target platform is Android
    dir = Directory('/tmp/workout'); // So it's need only for developing
    if (!await dir.exists()) {
      await dir.create();
    }
  } else if (Platform.isAndroid) {
    dir = await getApplicationDocumentsDirectory();
  }

  store = await openStore(
    directory: '${dir.path}/objectbox',
  );
}
