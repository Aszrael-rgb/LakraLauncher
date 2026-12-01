import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/theme/components/wall_style.dart';

/// Pared de ladrillo de noche, con relieve y desgaste.
///
/// Cada ladrillo tiene su tono, un degradado de luz (arriba más claro, abajo
/// en sombra), un bisel iluminado, la sombra que proyecta sobre la junta,
/// poros, esquinas desconchadas y, a veces, grietas finas. Encima van manchas
/// de humedad, salitre, restos de carteles arrancados y el foco de luz que cae
/// desde arriba a la derecha. La luz de cada ladrillo depende de su distancia
/// al foco, así que los cercanos brillan más.
class WallPainter extends CustomPainter {
  const WallPainter();

  static const _brickW = 88.0;
  static const _brickH = 34.0;
  static const _joint = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rnd = Jitter('brick-wall-v2');
    final lamp = Offset(size.width * 0.72, -size.height * 0.08);
    final reach = size.longestSide * 0.7;

    // Mortero: el fondo que asoma por las juntas, con algo de grano.
    canvas.drawRect(rect, Paint()..color = WallStyle.mortar);
    final mortarGrain = Paint();
    for (var i = 0; i < (size.width * size.height / 2600).clamp(80, 900); i++) {
      mortarGrain.color = WallStyle.highlight.withValues(
        alpha: rnd.range(0.015, 0.05),
      );
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.4, 1.1),
        mortarGrain,
      );
    }

    final body = Paint();
    final bevel = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    final castShadow = Paint()
      ..strokeWidth = 2.4
      ..color = WallStyle.shadow.withValues(alpha: 0.6);
    final sideShadow = Paint()
      ..strokeWidth = 1.6
      ..color = WallStyle.shadow.withValues(alpha: 0.38);
    final pit = Paint();
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = WallStyle.shadow.withValues(alpha: 0.7);
    final crackLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = WallStyle.highlight.withValues(alpha: 0.08);
    final chip = Paint()..color = WallStyle.mortar;

    for (var row = 0; row * _brickH < size.height + _brickH; row++) {
      final offset = row.isOdd ? -_brickW / 2 : 0.0;
      for (var col = 0; col * _brickW + offset < size.width; col++) {
        final x = col * _brickW + offset;
        final y = row * _brickH;
        // Ladrillos ligeramente irregulares.
        final r = Rect.fromLTRB(
          x + _joint / 2 + rnd.range(-0.6, 0.6),
          y + _joint / 2 + rnd.range(-0.5, 0.5),
          x + _brickW - _joint / 2 + rnd.range(-0.6, 0.6),
          y + _brickH - _joint / 2 + rnd.range(-0.5, 0.5),
        );

        // Tono base: oliva oscuro, con algún ladrillo rojizo o quemado.
        final pick = rnd.next();
        final base = pick < 0.08
            ? Color.lerp(
                WallStyle.redBrickDark,
                WallStyle.redBrickLight,
                rnd.next(),
              )!
            : pick < 0.2
            ? WallStyle.burntBrick
            : Color.lerp(
                WallStyle.brickDark,
                WallStyle.brickLight,
                rnd.next(),
              )!;

        // Cuanta más cerca del foco, más luz recibe.
        final light = (1 - (r.center - lamp).distance / reach).clamp(0.0, 1.0);
        final lit = Color.lerp(base, WallStyle.brickLit, light * light * 0.42)!;
        final top = Color.lerp(lit, WallStyle.highlight, 0.04 + 0.1 * light)!;
        final bottom = Color.lerp(lit, WallStyle.shadow, 0.55)!;

        final rr = RRect.fromRectAndRadius(r, const Radius.circular(2.6));
        body.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, lit, bottom],
          stops: const [0, 0.42, 1],
        ).createShader(r);
        canvas.drawRRect(rr, body);

        // Sombra que el ladrillo proyecta sobre la junta de abajo y del lado
        // contrario a la luz (la luz viene de arriba a la derecha).
        canvas.drawLine(
          Offset(r.left + 1, r.bottom + 1.3),
          Offset(r.right - 1, r.bottom + 1.3),
          castShadow,
        );
        canvas.drawLine(
          Offset(r.left - 1.1, r.top + 2),
          Offset(r.left - 1.1, r.bottom),
          sideShadow,
        );

        // Bisel iluminado en el canto superior y el derecho.
        bevel.color = WallStyle.highlight.withValues(alpha: 0.05 + 0.2 * light);
        canvas.drawLine(
          Offset(r.left + 2.5, r.top + 0.9),
          Offset(r.right - 2.5, r.top + 0.9),
          bevel,
        );
        bevel.color = WallStyle.highlight.withValues(
          alpha: 0.03 + 0.12 * light,
        );
        canvas.drawLine(
          Offset(r.right - 0.9, r.top + 2.5),
          Offset(r.right - 0.9, r.bottom - 3),
          bevel,
        );

        // Poros y relieve de la superficie.
        for (var i = 0; i < 7; i++) {
          final p = Offset(
            rnd.range(r.left + 3, r.right - 3),
            rnd.range(r.top + 3, r.bottom - 3),
          );
          final dark = rnd.next() > 0.35;
          pit.color = dark
              ? WallStyle.shadow.withValues(alpha: rnd.range(0.18, 0.42))
              : WallStyle.highlight.withValues(alpha: rnd.range(0.04, 0.1));
          canvas.drawCircle(p, rnd.range(0.5, 1.5), pit);
        }

        // Moteado: zonas más claras y más oscuras dentro del ladrillo.
        for (var i = 0; i < 3; i++) {
          final c = Offset(
            rnd.range(r.left, r.right),
            rnd.range(r.top, r.bottom),
          );
          final radius = rnd.range(6, 18);
          final darker = rnd.next() > 0.4;
          canvas.save();
          canvas.clipRRect(rr);
          canvas.drawCircle(
            c,
            radius,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  (darker ? WallStyle.shadow : WallStyle.highlight).withValues(
                    alpha: darker
                        ? rnd.range(0.1, 0.22)
                        : rnd.range(0.03, 0.07),
                  ),
                  Colors.transparent,
                ],
              ).createShader(Rect.fromCircle(center: c, radius: radius)),
          );
          canvas.restore();
        }

        // Esquinas desconchadas.
        if (rnd.next() < 0.18) {
          final left = rnd.next() < 0.5;
          final topCorner = rnd.next() < 0.5;
          final cx = left ? r.left : r.right;
          final cy = topCorner ? r.top : r.bottom;
          final sx = left ? 1.0 : -1.0;
          final sy = topCorner ? 1.0 : -1.0;
          final w = rnd.range(5, 11);
          final h = rnd.range(4, 8);
          canvas.drawPath(
            Path()
              ..moveTo(cx, cy)
              ..lineTo(cx + sx * w, cy)
              ..lineTo(cx + sx * w * 0.55, cy + sy * h * 0.45)
              ..lineTo(cx + sx * w * 0.2, cy + sy * h)
              ..lineTo(cx, cy + sy * h)
              ..close(),
            chip,
          );
        }

        // Grietas finas que cruzan algunos ladrillos.
        if (rnd.next() < 0.09) {
          final path = Path();
          var px = rnd.range(r.left + 6, r.right - 30);
          var py = rnd.range(r.top + 3, r.center.dy);
          path.moveTo(px, py);
          final steps = 4 + (rnd.next() * 3).floor();
          for (var i = 0; i < steps; i++) {
            px += rnd.range(5, 11);
            py += rnd.range(-3, 4.5);
            py = py.clamp(r.top + 2, r.bottom - 2);
            path.lineTo(px.clamp(r.left, r.right), py);
          }
          canvas.drawPath(path, crack);
          canvas.drawPath(path.shift(const Offset(0.6, 0.9)), crackLight);
        }

        // Hollín o suciedad en algunos ladrillos.
        if (rnd.next() < 0.12) {
          canvas.drawRRect(
            rr,
            Paint()
              ..shader = RadialGradient(
                center: Alignment(rnd.range(-0.6, 0.6), rnd.range(-0.5, 0.8)),
                radius: 0.9,
                colors: [
                  WallStyle.shadow.withValues(alpha: rnd.range(0.2, 0.38)),
                  Colors.transparent,
                ],
              ).createShader(r),
          );
        }
      }
    }

    // Manchas de humedad que chorrean desde arriba.
    for (var i = 0; i < 10; i++) {
      final x = rnd.range(0, size.width);
      final w = rnd.range(16, 54);
      final h = rnd.range(size.height * 0.18, size.height * 0.62);
      final stain = Rect.fromLTWH(x, 0, w, h);
      canvas.drawRect(
        stain,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              WallStyle.shadow.withValues(alpha: rnd.range(0.22, 0.36)),
              Colors.transparent,
            ],
          ).createShader(stain),
      );
    }

    // Salitre: velos blanquecinos cerca del suelo.
    for (var i = 0; i < 7; i++) {
      final c = Offset(
        rnd.range(0, size.width),
        rnd.range(size.height * 0.7, size.height * 1.05),
      );
      final radius = rnd.range(60, 150);
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              WallStyle.saltpeter.withValues(alpha: rnd.range(0.05, 0.09)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: c, radius: radius)),
      );
    }

    // Restos de carteles arrancados, pegados aún a la pared.
    for (var i = 0; i < 5; i++) {
      final c = Offset(rnd.range(0, size.width), rnd.range(0, size.height));
      final w = rnd.range(40, 110);
      final h = rnd.range(30, 80);
      final path = Path()..moveTo(c.dx, c.dy);
      var angle = 0.0;
      const points = 14;
      for (var k = 0; k <= points; k++) {
        angle = k / points * 6.2832;
        final jag = rnd.range(0.62, 1.0);
        path.lineTo(
          c.dx + w / 2 * jag * _cos(angle),
          c.dy + h / 2 * jag * _sin(angle),
        );
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = WallStyle.posterScraps.withValues(
            alpha: rnd.range(0.07, 0.15),
          ),
      );
    }

    // Luz del foco.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.48, -1.12),
          radius: 0.95,
          colors: [
            WallStyle.spotlight.withValues(alpha: 0.4),
            WallStyle.spotlightEdge.withValues(alpha: 0.12),
            Colors.transparent,
          ],
          stops: const [0, 0.45, 1],
        ).createShader(rect),
    );

    // Viñeta.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: [
            Colors.transparent,
            WallStyle.shadow.withValues(alpha: 0.85),
          ],
          stops: const [0.38, 1],
        ).createShader(rect),
    );
  }

  static double _cos(double a) => math.cos(a);
  static double _sin(double a) => math.sin(a);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
