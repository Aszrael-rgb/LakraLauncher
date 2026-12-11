import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/button_prompt_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Tecla (ESC, ALT…): contorno fino de hueso sobre fondo oscuro.
class KeyHint extends StatelessWidget {
  const KeyHint(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: ButtonPromptStyle.keyBorder, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: LakraFonts.label,
          color: ButtonPromptStyle.keyInk,
          fontSize: LakraText.micro,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
