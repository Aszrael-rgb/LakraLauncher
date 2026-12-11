import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/store_style.dart';

/// Cinta de precaución (rayas diagonales rojas y negras) que separa la
/// cabecera de la tienda del catálogo, como en una obra de la calle.
class StoreAwning extends StatelessWidget {
  const StoreAwning({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 10,
    width: double.infinity,
    child: CustomPaint(painter: _TapePainter()),
  );
}

class _TapePainter extends CustomPainter {
  const _TapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = StoreStyle.awningStripeAlt,
    );
    final red = Paint()..color = StoreStyle.awningStripe;
    const step = 22.0;
    for (var x = -size.height; x < size.width + size.height; x += step * 2) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + step, size.height)
          ..lineTo(x + step + size.height, 0)
          ..lineTo(x + size.height, 0)
          ..close(),
        red,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
