import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/sticker_style.dart';

/// Pegatina troquelada: borde blanco, contorno de tinta y sombra.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.fill = StickerStyle.fill,
    this.angle = 0,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.circle = false,
  });

  final Widget child;
  final Color fill;
  final double angle;
  final double radius;
  final EdgeInsets padding;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final shape = circle ? BoxShape.circle : BoxShape.rectangle;
    final outerRadius = circle ? null : BorderRadius.circular(radius + 4);
    final innerRadius = circle ? null : BorderRadius.circular(radius);
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: StickerStyle.rim,
          shape: shape,
          borderRadius: outerRadius,
          border: Border.all(color: StickerStyle.outline, width: 1.4),
          boxShadow: StickerStyle.shadows,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              shape: shape,
              borderRadius: innerRadius,
              border: Border.all(color: StickerStyle.outline, width: 2),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
