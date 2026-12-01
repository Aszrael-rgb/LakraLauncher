import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/utils/jitter.dart';

/// Marco dibujado a mano con marcador alrededor de un elemento.
class MarkerOutline extends CustomPainter {
  const MarkerOutline({
    required this.color,
    required this.seed,
    this.width = 4,
    this.progress = 1,
  });

  final Color color;
  final String seed;
  final double width;

  /// Fracción del trazo dibujada (0 a 1), para animar el rotulador.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Jitter(seed);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset j(double x, double y) =>
        Offset(x + rnd.range(-3, 3), y + rnd.range(-3, 3));
    final path = Path()
      ..moveTo(j(4, 4).dx, j(4, 4).dy)
      ..quadraticBezierTo(
        size.width / 2,
        rnd.range(-3, 3),
        size.width - 4 + rnd.range(-3, 3),
        4 + rnd.range(-2, 2),
      )
      ..quadraticBezierTo(
        size.width + rnd.range(-2, 3),
        size.height / 2,
        size.width - 4 + rnd.range(-3, 3),
        size.height - 4 + rnd.range(-3, 3),
      )
      ..quadraticBezierTo(
        size.width / 2,
        size.height + rnd.range(-2, 3),
        4 + rnd.range(-3, 3),
        size.height - 4 + rnd.range(-3, 3),
      )
      ..quadraticBezierTo(
        rnd.range(-3, 2),
        size.height / 2,
        8 + rnd.range(-2, 2),
        14 + rnd.range(-3, 3),
      );
    if (progress >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    if (progress <= 0) return;
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * progress;
    for (final metric in metrics) {
      if (remaining <= 0) break;
      final take = remaining.clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(0, take), paint);
      remaining -= take;
    }
  }

  @override
  bool shouldRepaint(covariant MarkerOutline old) =>
      old.color != color ||
      old.seed != seed ||
      old.width != width ||
      old.progress != progress;
}
