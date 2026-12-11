import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/theme/components/dialog_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

Future<void> showGamepadKeyboard(
  BuildContext context, {
  required TextEditingController controller,
  required Color accent,
  required ValueChanged<String> onChanged,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _GamepadKeyboardDialog(
      controller: controller,
      accent: accent,
      onChanged: onChanged,
    ),
  );
}

class _GamepadKeyboardDialog extends StatefulWidget {
  const _GamepadKeyboardDialog({
    required this.controller,
    required this.accent,
    required this.onChanged,
  });

  final TextEditingController controller;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  State<_GamepadKeyboardDialog> createState() => _GamepadKeyboardDialogState();
}

class _GamepadKeyboardDialogState extends State<_GamepadKeyboardDialog> {
  static const _rows = [
    ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ñ'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M', '⌫'],
    ['ESPACIO', '-', '.', 'BORRAR', 'LISTO'],
  ];

  int _row = 1;
  int _column = 0;

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, _handleGamepadAction);
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    super.dispose();
  }

  bool _handleGamepadAction(GamepadAction action) {
    switch (action) {
      case GamepadAction.up:
        setState(() {
          _row = (_row - 1).clamp(0, _rows.length - 1).toInt();
          _column = _column.clamp(0, _rows[_row].length - 1).toInt();
        });
      case GamepadAction.down:
        setState(() {
          _row = (_row + 1).clamp(0, _rows.length - 1).toInt();
          _column = _column.clamp(0, _rows[_row].length - 1).toInt();
        });
      case GamepadAction.left:
        setState(
          () =>
              _column = (_column - 1).clamp(0, _rows[_row].length - 1).toInt(),
        );
      case GamepadAction.right:
        setState(
          () =>
              _column = (_column + 1).clamp(0, _rows[_row].length - 1).toInt(),
        );
      case GamepadAction.accept:
        _activate(_rows[_row][_column]);
      case GamepadAction.back:
        Navigator.of(context).pop();
      case GamepadAction.keyboard:
      case GamepadAction.leftShoulder:
      case GamepadAction.rightShoulder:
      case GamepadAction.bigPicture:
        return true;
    }
    return true;
  }

  void _activate(String key) {
    if (key == 'LISTO') {
      Navigator.of(context).pop();
      return;
    }

    final value = widget.controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    var start = selection.start;
    var end = selection.end;
    var inserted = key;

    if (key == 'BORRAR') {
      widget.controller.value = const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
      widget.onChanged('');
      return;
    }
    if (key == '⌫') {
      inserted = '';
      if (start == end && start > 0) start--;
    } else if (key == 'ESPACIO') {
      inserted = ' ';
    }

    final text = value.text.replaceRange(start, end, inserted);
    final cursor = start + inserted.length;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Dialog(
      backgroundColor: DialogStyle.background,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: DialogStyle.border),
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: SizedBox(
        width: width < 680 ? width - 48 : 620,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'TECLADO',
                      style: TextStyle(
                        fontFamily: LakraFonts.poster,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        color: DialogStyle.title,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar teclado',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              TextField(
                controller: widget.controller,
                autofocus: true,
                onChanged: widget.onChanged,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              for (var row = 0; row < _rows.length; row++) ...[
                if (row > 0) const SizedBox(height: 6),
                Row(
                  children: [
                    for (
                      var column = 0;
                      column < _rows[row].length;
                      column++
                    ) ...[
                      if (column > 0) const SizedBox(width: 5),
                      Expanded(
                        flex: _rows[row][column] == 'ESPACIO' ? 3 : 1,
                        child: _keyboardKey(
                          _rows[row][column],
                          selected: row == _row && column == _column,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _keyboardKey(String label, {required bool selected}) {
    return SizedBox(
      height: 42,
      child: OutlinedButton(
        onPressed: () => _activate(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          foregroundColor: selected
              ? DialogStyle.keySelectedInk
              : DialogStyle.keyInk,
          backgroundColor: selected ? DialogStyle.keySelected : DialogStyle.key,
          side: BorderSide(
            color: selected ? DialogStyle.keySelected : DialogStyle.keyLine,
            width: selected ? 2 : 1,
          ),
          elevation: selected ? 3 : 0,
          shape: const RoundedRectangleBorder(),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
