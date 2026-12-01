import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/theme/shadows.dart';

/// Hoja de papel que envuelve a [child].
class PaperSheet extends StatelessWidget {
  const PaperSheet({
    super.key,
    required this.child,
    this.seed = 'sheet',
    this.padding = const EdgeInsets.all(18),
    this.angle = 0,
    this.radius = 3,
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
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow ? paperShadow : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: CustomPaint(
            painter: PaperPainter(seed: seed),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
