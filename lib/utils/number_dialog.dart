import 'package:material_ui/material_ui.dart';


class NumberDialog extends StatefulWidget {
  final String title;
  final num? initialNumber;
  final String? Function(String)? validator;
  final num? Function(String)? parser;

  const NumberDialog({
    super.key,
    required this.title,
    this.initialNumber,
    this.validator,
    this.parser,
  });

  static Future<num?> show({
    required BuildContext context,
    String? title,
    num? initialNumber,
    String? Function(String)? validator,
    num? Function(String)? parser,
  }) => showDialog<num?>(
    context: context,
    builder: (context) => NumberDialog(
      title: title ?? "Number picker",
      initialNumber: initialNumber,
      validator: validator,
      parser: parser,
    ),
  );

  @override
  State<NumberDialog> createState() => _NumberDialogState();
}
class _NumberDialogState extends State<NumberDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNumber?.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          errorText: _error,
          border: OutlineInputBorder(),
        ),
        onChanged: (widget.validator != null)
          ? (value) => setState(() => _error = widget.validator!.call(value))
          : null,
        onSubmitted: (value) {
          if (_error != null) return;
          Navigator.pop(context, widget.parser?.call(_controller.text));
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: (_error == null)
            ? () => Navigator.pop(context, widget.parser?.call(_controller.text))
            : null,
          child: Text("Done"),
        ),
      ],
    );
  }
}

String? doubleValidator(String value, double? min, double?max) {
  final v = double.tryParse(value);
  if (v == null) return "Value must be a number!";

  if (min != null && v < min) return "Value must be greater than $min!";
  if (max != null && v > max) return "Value must be smaller than $max!";
  return null;
}
String? intValidator(String value, int? min, int? max) {
  final v = int.tryParse(value);
  if (v == null) return "Value must be an integer!";

  if (min != null && v < min) return "Value must be greater than $min!";
  if (max != null && v > max) return "Value must be smaller than $max!";
  return null;
}
