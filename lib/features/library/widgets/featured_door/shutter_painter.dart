import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/theme/components/featured_door_style.dart';

/// Lamas horizontales de la persiana con luz desde arriba.
class ShutterPainter extends CustomPainter {
  const ShutterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: FeaturedDoorStyle.shutterGradient,
        ).createShader(rect),
    );
    const slat = 26.0;
    final line = Paint()
      ..color = FeaturedDoorStyle.slatLine.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    final light = Paint()
      ..color = FeaturedDoorStyle.slatShine.withValues(alpha: 0.07)
      ..strokeWidth = 1.5;
    for (var y = slat; y < size.height; y += slat) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      canvas.drawLine(Offset(0, y + 2), Offset(size.width, y + 2), light);
    }
    final rnd = Jitter('shutter');
    final grit = Paint();
    for (var i = 0; i < 260; i++) {
      grit.color = FeaturedDoorStyle.grit.withValues(
        alpha: rnd.range(0.05, 0.16),
      );
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.5, 1.6),
        grit,
      );
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1.1),
          radius: 1.1,
          colors: [
            FeaturedDoorStyle.light.withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
