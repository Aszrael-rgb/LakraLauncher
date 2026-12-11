import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/theme/components/paper_style.dart';

/// Hoja de papel con fibras, manchas, dobleces y viñeta.
class PaperPainter extends CustomPainter {
  const PaperPainter({this.seed = 'paper', this.color});

  final String seed;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = color ?? PaperStyle.sheet);
    final rnd = Jitter(seed);
    for (var i = 0; i < 6; i++) {
      final center = Offset(
        rnd.range(0, size.width),
        rnd.range(0, size.height),
      );
      final radius = rnd.range(40, 140);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              PaperStyle.stain.withValues(alpha: rnd.range(0.03, 0.08)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
    final speck = Paint();
    for (var i = 0; i < (size.width * size.height / 900).clamp(40, 600); i++) {
      speck.color = PaperStyle.grain.withValues(alpha: rnd.range(0.03, 0.1));
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.3, 1.0),
        speck,
      );
    }
    final fold = Paint()
      ..color = PaperStyle.grain.withValues(alpha: 0.05)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(size.width * rnd.range(0.3, 0.7), 0),
      Offset(size.width * rnd.range(0.3, 0.7), size.height),
      fold,
    );
    canvas.drawLine(
      Offset(0, size.height * rnd.range(0.3, 0.7)),
      Offset(size.width, size.height * rnd.range(0.3, 0.7)),
      fold,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.1,
          colors: [
            Colors.transparent,
            PaperStyle.grain.withValues(alpha: 0.12),
          ],
          stops: const [0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant PaperPainter old) =>
      old.seed != seed || old.color != color;
}
