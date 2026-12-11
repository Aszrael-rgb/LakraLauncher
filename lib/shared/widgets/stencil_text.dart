import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/typography.dart';

/// Titular grueso (Segoe UI Black). [outline] y [shadow] se aceptan por
/// compatibilidad pero ya no se dibujan: Lakra va sin efectos de cartel.
class StencilText extends StatelessWidget {
  const StencilText(
    this.text, {
    super.key,
    this.size = 28,
    this.color,
    this.outline,
    this.shadow,
    this.maxLines,
    this.align,
    this.letterSpacing = 1,
  });

  final String text;
  final double size;
  final Color? color;
  final Color? outline;
  final Color? shadow;
  final int? maxLines;
  final TextAlign? align;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    textAlign: align,
    style: TextStyle(
      fontFamily: LakraFonts.poster,
      fontWeight: FontWeight.w900,
      fontSize: size,
      height: 1.0,
      letterSpacing: letterSpacing * 0.5,
      color: color ?? LakraText.color,
    ),
  );
}
