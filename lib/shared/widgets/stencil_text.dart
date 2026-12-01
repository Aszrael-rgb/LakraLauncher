import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/typography.dart';

/// Titular de cartel: Impact con contorno de tinta y sombra desplazada.
class StencilText extends StatelessWidget {
  const StencilText(
    this.text, {
    super.key,
    this.size = 28,
    this.color = LakraText.color,
    this.outline,
    this.shadow,
    this.maxLines,
    this.align,
    this.letterSpacing = 1,
  });

  final String text;
  final double size;
  final Color color;
  final Color? outline;
  final Color? shadow;
  final int? maxLines;
  final TextAlign? align;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: LakraFonts.poster,
      fontSize: size,
      height: 1.0,
      letterSpacing: letterSpacing,
    );
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    return Stack(
      children: [
        if (shadow != null)
          Transform.translate(
            offset: Offset(-size * 0.045, size * 0.075),
            child: Text(
              text,
              maxLines: maxLines,
              overflow: overflow,
              textAlign: align,
              style: base.copyWith(color: shadow),
            ),
          ),
        if (outline != null)
          Text(
            text,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: align,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = size * 0.14
                ..strokeJoin = StrokeJoin.round
                ..color = outline!,
            ),
          ),
        Text(
          text,
          maxLines: maxLines,
          overflow: overflow,
          textAlign: align,
          style: base.copyWith(color: color),
        ),
      ],
    );
  }
}
