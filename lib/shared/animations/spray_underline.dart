import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

/// Subrayado del color de la mascota: una barra redondeada que crece de
/// izquierda a derecha al activarse y se retrae al apagarse. [dripLength] se
/// acepta por compatibilidad; solo reserva el mismo alto que antes.
class SprayUnderline extends ConsumerWidget {
  const SprayUnderline({
    super.key,
    required this.active,
    required this.color,
    this.width = 56,
    this.thickness = 4,
    this.dripLength = 12,
    this.duration = const Duration(milliseconds: 620),
  });

  final bool active;
  final Color color;
  final double width;
  final double thickness;
  final double dripLength;
  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still =
        ref.watch(reduceMotionProvider) ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: active ? 1.0 : 0.0),
      duration: still ? Duration.zero : duration,
      builder: (context, value, _) => CustomPaint(
        size: Size(width, thickness + dripLength + 3),
        painter: _SprayPainter(
          progress: value,
          color: color,
          thickness: thickness,
          dripLength: dripLength,
        ),
      ),
    );
  }
}

class _SprayPainter extends CustomPainter {
  _SprayPainter({
    required this.progress,
    required this.color,
    required this.thickness,
    required this.dripLength,
  });

  final double progress;
  final Color color;
  final double thickness;
  final double dripLength;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final line = Curves.easeOutExpo.transform(progress);
    final length = (size.width * line).clamp(thickness, size.width);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, length, thickness),
        Radius.circular(thickness / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SprayPainter old) =>
      old.progress != progress || old.color != color;
}
