import 'package:flutter/material.dart';

import '../theme/lakra_colors.dart';

/// Indicación de un botón del mando con su acción (A · Jugar, B · Volver…).
class ButtonPrompt extends StatelessWidget {
  const ButtonPrompt({
    super.key,
    required this.glyph,
    required this.label,
    this.large = false,
    this.onDark = false,
  });

  final String glyph;
  final String label;
  final bool large;
  final bool onDark;

  static Color _colorFor(String glyph) => switch (glyph) {
    'A' => const Color(0xFF3FA34D),
    'B' => LakraColors.red,
    'X' => const Color(0xFF2F6FD6),
    'Y' => LakraColors.yellow,
    _ => Colors.white,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(glyph);
    final size = large ? 30.0 : 24.0;
    final isFace = glyph.length == 1;
    final glyphColor = color.computeLuminance() > 0.5
        ? LakraColors.ink
        : Colors.white;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isFace ? size : null,
          height: size,
          padding: isFace ? null : const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: isFace ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isFace ? null : BorderRadius.circular(size / 2),
            color: color,
            border: Border.all(
              color: onDark ? Colors.white : LakraColors.ink,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), offset: Offset(1.5, 2)),
            ],
          ),
          child: Text(
            glyph,
            style: TextStyle(
              fontFamily: LakraFonts.poster,
              color: glyphColor,
              fontSize: large ? 15 : 13,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontFamily: LakraFonts.label,
            color: onDark ? Colors.white : LakraColors.ink,
            fontSize: large ? 15 : LakraText.caption,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// Fila de prompts separados, para pies de pantalla.
class ButtonPromptBar extends StatelessWidget {
  const ButtonPromptBar({
    super.key,
    required this.prompts,
    this.large = false,
    this.onDark = false,
  });

  final List<(String glyph, String label)> prompts;
  final bool large;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: large ? 26 : 16,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (glyph, label) in prompts)
        ButtonPrompt(glyph: glyph, label: label, large: large, onDark: onDark),
    ],
  );
}
