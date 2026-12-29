import 'package:material_ui/material_ui.dart';


final List<Color> _colors = [
  Colors.grey,

  Colors.red,
  Colors.pink,
  Colors.purple,
  Colors.deepPurple,
  Colors.indigo,
  Colors.blue,
  Colors.lightBlue,
  Colors.cyan,
  Colors.teal,
  Colors.green,
  Colors.lightGreen,
  Colors.lime,
  Colors.yellow,
  Colors.amber,
  Colors.orange,
  Colors.deepOrange,
  Colors.brown,
];

class ColorPickerDialog extends StatefulWidget {
  final Color? initialColor;

  const ColorPickerDialog({
    super.key,
    this.initialColor,
  });

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();

  static Future<Color?> show({
    required BuildContext context,
    Color? initialColor,
  }) => showDialog<Color?>(
    context: context,
    builder: (context) => ColorPickerDialog(
      initialColor: initialColor,
    ),
  );
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late Color? _currentColor = widget.initialColor;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Pick a color"),
      content: _buildContent(),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _currentColor),
          child: Text("Done"),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Material(
      type: .transparency,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _colors.map((color) {
          return Ink(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: .circle,
              color: color,
            ),
            child: InkWell(
              customBorder: CircleBorder(),
              onTap: () => setState(() => _currentColor = color),
              child: (_currentColor?.toARGB32() == color.toARGB32())
                ? const Icon(Icons.done)
                : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}
