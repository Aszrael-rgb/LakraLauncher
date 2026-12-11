import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/sticker_style.dart';

/// Etiqueta plana de color con esquinas casi rectas. Los parámetros de ángulo
/// y círculo se aceptan por compatibilidad, pero ya no se inclina nada.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.fill,
    this.angle = 0,
    this.radius = 2,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.circle = false,
  });

  final Widget child;
  final Color? fill;
  final double angle;
  final double radius;
  final EdgeInsets padding;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill ?? StickerStyle.fill,
        borderRadius: BorderRadius.circular(circle ? 3 : radius.clamp(0, 6)),
        boxShadow: StickerStyle.shadows,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
