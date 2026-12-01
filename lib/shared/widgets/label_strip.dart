import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/label_strip_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Tira de rotuladora: fondo negro, texto mono blanco.
class LabelStrip extends StatelessWidget {
  const LabelStrip(
    this.text, {
    super.key,
    this.color = LabelStripStyle.background,
    this.foreground = LabelStripStyle.text,
    this.size = LakraText.caption,
    this.angle = 0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  });

  final String text;
  final Color color;
  final Color foreground;
  final double size;
  final double angle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
          boxShadow: LabelStripStyle.shadows,
        ),
        child: Padding(
          padding: padding,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: LakraFonts.label,
              fontWeight: FontWeight.w700,
              fontSize: size,
              color: foreground,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
