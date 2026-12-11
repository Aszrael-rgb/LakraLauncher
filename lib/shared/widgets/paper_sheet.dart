import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/painters/paper_painter.dart';

/// Hoja de hueso que envuelve a [child] (avisos y notas). Sin inclinación.
class PaperSheet extends StatelessWidget {
  const PaperSheet({
    super.key,
    required this.child,
    this.seed = 'sheet',
    this.padding = const EdgeInsets.all(18),
    this.angle = 0,
    this.radius = 2,
    this.shadow = true,
  });

  final Widget child;
  final String seed;
  final EdgeInsets padding;
  final double angle;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: PaperPainter(seed: seed),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
