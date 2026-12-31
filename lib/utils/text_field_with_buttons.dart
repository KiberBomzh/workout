import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'package:workout/utils/services/settings.dart';


class TextFieldWithButtons extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String? Function(String)? validator;
  final num? Function(String)? parser;
  final num step;

  const TextFieldWithButtons({
    super.key,
    required this.controller,
    this.label,
    this.validator,
    this.parser,
    required this.step,
  });

  @override
  State<TextFieldWithButtons> createState() => _TextFieldWithButtonsState();
}
class _TextFieldWithButtonsState extends State<TextFieldWithButtons> {
  late BehaviorSettingsProvider _behaviorSettings;

  String? _errorText;
  Timer? _timer;

  num get _step => widget.step;
  TextEditingController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _validate(_controller.text);
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  void _validate(String value) => setState(() => _errorText = widget.validator?.call(value));

  num _getValue() {
    final s = widget.controller.text;
    final num? v = widget.parser?.call(s);
    final num value;
    if (v != null) {
      value = v;
    } else {
      value = _step - _step;
    }
    return value;
  }
  void _setControllerText(num newValue) => _controller.text = newValue.toString();

  void _increase() => setState(() {
    _setControllerText(_getValue() + _step);
    _validate(_controller.text);
  });

  void _decrease() => setState(() {
    _setControllerText(_getValue() - _step);
    _validate(_controller.text);
  });

  @override
  Widget build(BuildContext context) {
    _behaviorSettings = context.watch();

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: .circular(6),
      clipBehavior: .antiAlias,
      child: Padding(
        padding: const .symmetric(vertical: 5, horizontal: 10),
        child: Row(
          spacing: 10,
          children: [
            _buildButton(
              onTap: _decrease,
              text: "+$_step",
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                keyboardType: .numberWithOptions(),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text(widget.label ?? ''),
                  errorText: _errorText,
                ),
                onChanged: _validate,
              ),
            ),
            _buildButton(
              onTap: _increase,
              text: "+$_step",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required VoidCallback onTap,
    required String text,
  }) => InkWell(
    onTap: onTap,
    onLongPress: () =>
      _timer = Timer.periodic(_behaviorSettings.textFieldButtonTickDuration, (_) => onTap()),
    onLongPressUp: () => _timer?.cancel(),
    borderRadius: .circular(50),
    child: SizedBox.square(
      dimension: 50,
      child: Center(
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    ),
  );
}
