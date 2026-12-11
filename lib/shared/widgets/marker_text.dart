import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/typography.dart';

/// Nota escrita a mano con marcador.
class MarkerText extends StatelessWidget {
  const MarkerText(
    this.text, {
    super.key,
    this.size = 16,
    this.color,
    this.maxLines,
    this.align,
    this.height = 1.15,
  });

  final String text;
  final double size;
  final Color? color;
  final int? maxLines;
  final TextAlign? align;
  final double height;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    textAlign: align,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: LakraFonts.marker,
      fontSize: size,
      color: color ?? LakraText.color,
      height: height,
      fontWeight: FontWeight.w700,
    ),
  );
}
