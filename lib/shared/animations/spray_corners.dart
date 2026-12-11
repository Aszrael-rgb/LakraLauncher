import 'package:flutter/material.dart';

/// Borde del color de la mascota alrededor de la portada enfocada. Aparece al
/// ganar el foco y se apaga al perderlo.
class SprayCorners extends StatelessWidget {
  const SprayCorners({super.key, required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: active ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutExpo,
      builder: (context, value, _) =>
          CustomPaint(painter: _CornersPainter(value, color)),
    );
  }
}

class _CornersPainter extends CustomPainter {
  _CornersPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    // Borde redondeado del color de la mascota, como las fichas de Lakra.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(1.5),
        const Radius.circular(10),
      ),
      Paint()
        ..color = color.withValues(alpha: progress)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_CornersPainter old) =>
      old.progress != progress || old.color != color;
}
