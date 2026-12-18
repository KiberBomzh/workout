import 'package:material_ui/material_ui.dart';


Future<void> askBefore({
  required BuildContext context,
  VoidCallback? action,
  Widget? content,
}) async {
  final VoidCallback? doAction;
  if (action != null) {
    doAction = () {
      action();
      Navigator.pop(context);
    };
  } else {
    doAction = null;
  }

  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("Are you sure?"),
      content: content,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: doAction,
          child: Text("Yes"),
        ),
      ],
    ),
  );
}
