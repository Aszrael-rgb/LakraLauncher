import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/paper_style.dart';

/// Tira de cinta adhesiva semitransparente.
class Tape extends StatelessWidget {
  const Tape({
    super.key,
    this.width = 64,
    this.height = 20,
    this.angle = -0.08,
    this.color = PaperStyle.tape,
  });

  final double width;
  final double height;
  final double angle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: ClipPath(
        clipper: const _TapeClipper(),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.9),
            border: Border.symmetric(
              horizontal: BorderSide(
                color: PaperStyle.tapeEdge.withValues(alpha: 0.28),
                width: 1,
              ),
            ),
            gradient: LinearGradient(
              colors: [
                PaperStyle.tapeShine.withValues(alpha: 0.25),
                Colors.transparent,
                PaperStyle.tapeShine.withValues(alpha: 0.18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TapeClipper extends CustomClipper<Path> {
  const _TapeClipper();

  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 0);
    const zig = 3.0;
    var y = 0.0;
    var flip = true;
    while (y < size.height) {
      y += size.height / 5;
      path.lineTo(flip ? zig : 0, math.min(y, size.height));
      flip = !flip;
    }
    path.lineTo(size.width, size.height);
    y = size.height;
    while (y > 0) {
      y -= size.height / 5;
      path.lineTo(flip ? size.width - zig : size.width, math.max(y, 0));
      flip = !flip;
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
