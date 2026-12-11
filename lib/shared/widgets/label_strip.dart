import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/label_strip_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Etiqueta de datos: caja plana con una barra de color a la izquierda (el
/// color de la plataforma) y texto mono.
class LabelStrip extends StatelessWidget {
  const LabelStrip(
    this.text, {
    super.key,
    this.color,
    this.foreground,
    this.size = LakraText.caption,
    this.angle = 0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  });

  final String text;
  final Color? color;
  final Color? foreground;
  final double size;
  final double angle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LabelStripStyle.background,
        border: Border(
          left: BorderSide(
            color: color ?? LabelStripStyle.background,
            width: 3,
          ),
        ),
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
            color: foreground ?? LabelStripStyle.text,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
