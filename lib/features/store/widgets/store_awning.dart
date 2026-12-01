import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/store_style.dart';

/// Toldo a rayas rojas y blancas con el borde festoneado.
class StoreAwning extends StatelessWidget {
  const StoreAwning({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 40,
    width: double.infinity,
    child: CustomPaint(painter: _AwningPainter()),
  );
}

class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 38.0;
    final count = (size.width / stripe).ceil() + 1;
    final body = size.height - 14;
    for (var i = 0; i < count; i++) {
      final x = i * stripe;
      final color = i.isEven
          ? StoreStyle.awningStripe
          : StoreStyle.awningStripeAlt;
      canvas.drawRect(
        Rect.fromLTWH(x, 0, stripe, body),
        Paint()..color = color,
      );
      // Festón semicircular al final de cada franja.
      canvas.drawArc(
        Rect.fromLTWH(x, body - stripe / 2, stripe, stripe),
        0,
        3.14159,
        true,
        Paint()..color = color,
      );
      canvas.drawArc(
        Rect.fromLTWH(x, body - stripe / 2, stripe, stripe),
        0,
        3.14159,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = StoreStyle.awningLine,
      );
    }
    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, 0),
      Paint()
        ..strokeWidth = 3
        ..color = StoreStyle.awningLine,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
