import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/button_prompt_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Tecla (ESC, ALT…) dibujada como un keycap de papel.
class KeyHint extends StatelessWidget {
  const KeyHint(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: ButtonPromptStyle.keyBackground,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: ButtonPromptStyle.keyInk, width: 1.4),
        boxShadow: const [
          BoxShadow(color: ButtonPromptStyle.keyInk, offset: Offset(1.5, 2)),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: LakraFonts.label,
          color: ButtonPromptStyle.keyInk,
          fontSize: LakraText.micro,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
