import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/launcher_settings.dart';
import '../../theme/lakra_colors.dart';

const _yellow = Color(0xFFFFD100);
const _blue = Color(0xFF0033A0);
const _red = Color(0xFFCE1126);

/// Sobre papel claro los murales necesitan más opacidad que sobre fondo oscuro.
final _boost = ColorFilter.matrix(<double>[
  1, 0, 0, 0, 0, //
  0, 1, 0, 0, 0, //
  0, 0, 1, 0, 0, //
  0, 0, 0, 2.6, 0, //
]);

/// Capa decorativa de arte urbano (Colombia · fútbol, Venezuela · béisbol).
///
/// Todo son vectores propios dibujados con `CustomPainter`; no se usan fotos
/// ni retratos. Va con opacidad baja para no competir con el contenido.
class UrbanBackdrop extends StatefulWidget {
  const UrbanBackdrop({
    super.key,
    required this.theme,
    required this.accent,
    this.animate = true,
  });

  final UrbanTheme theme;
  final Color accent;
  final bool animate;

  @override
  State<UrbanBackdrop> createState() => _UrbanBackdropState();
}

class _UrbanBackdropState extends State<UrbanBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(UrbanBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final shouldRun = widget.animate && widget.theme != UrbanTheme.none;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.theme == UrbanTheme.none) return const SizedBox.shrink();
    final colombia =
        widget.theme == UrbanTheme.colombia || widget.theme == UrbanTheme.both;
    final venezuela =
        widget.theme == UrbanTheme.venezuela || widget.theme == UrbanTheme.both;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              if (colombia)
                CustomPaint(
                  painter: ColombiaPainter(
                    t: _controller.value,
                    wide: !venezuela,
                    accent: widget.accent,
                  ),
                ),
              if (venezuela)
                CustomPaint(
                  painter: VenezuelaPainter(
                    t: _controller.value,
                    wide: !colombia,
                    accent: widget.accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Murales de fútbol: franjas tricolor, balón girando, dorsales 10 y 6.
class ColombiaPainter extends CustomPainter {
  const ColombiaPainter({
    required this.t,
    required this.wide,
    required this.accent,
  });

  final double t;
  final bool wide;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint()..colorFilter = _boost);
    final width = wide ? size.width : size.width * 0.5;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, width, size.height));

    // Franjas diagonales tricolor (50 / 25 / 25) que se deslizan despacio.
    final shift = math.sin(t * math.pi * 2) * 14;
    final stripe = Path();
    final bands = [(_yellow, 0.5), (_blue, 0.25), (_red, 0.25)];
    var y = size.height * 0.62 + shift;
    final bandHeight = size.height * 0.38;
    for (final (color, share) in bands) {
      final h = bandHeight * share;
      stripe
        ..reset()
        ..moveTo(0, y + 46)
        ..lineTo(width, y - 30)
        ..lineTo(width, y - 30 + h)
        ..lineTo(0, y + 46 + h)
        ..close();
      canvas.drawPath(stripe, Paint()..color = color.withValues(alpha: 0.085));
      y += h;
    }

    // Dorsales en estarcido, inclinados como un tag sobre la pared.
    _numeral(canvas, '10', Offset(width * 0.1, size.height * 0.5), 150, -0.12);
    _numeral(canvas, '6', Offset(width * 0.62, size.height * 0.72), 120, 0.1);

    // Balón de fútbol girando.
    _ball(
      canvas,
      Offset(width * 0.78, size.height * 0.84),
      54,
      t * math.pi * 2,
    );
    _splatter(canvas, Offset(width * 0.3, size.height * 0.9), _yellow, 7);
    canvas.restore();
    canvas.restore();
  }

  void _numeral(
    Canvas canvas,
    String text,
    Offset at,
    double fontSize,
    double angle,
  ) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final outline = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = _yellow.withValues(alpha: 0.22),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    outline.paint(canvas, Offset.zero);
    canvas.restore();
  }

  void _ball(Canvas canvas, Offset c, double r, double spin) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(spin);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()..color = LakraColors.paper.withValues(alpha: 0.07),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = LakraColors.paper.withValues(alpha: 0.2);
    canvas.drawCircle(Offset.zero, r, line);
    // Pentágono central + costuras hacia el borde.
    final pentagon = Path();
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final p = Offset(math.cos(a), math.sin(a)) * (r * 0.34);
      i == 0 ? pentagon.moveTo(p.dx, p.dy) : pentagon.lineTo(p.dx, p.dy);
      final outer = Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawLine(p, outer, line);
    }
    pentagon.close();
    canvas.drawPath(
      pentagon,
      Paint()..color = LakraColors.paper.withValues(alpha: 0.16),
    );
    canvas.drawPath(pentagon, line);
    canvas.restore();
  }

  void _splatter(Canvas canvas, Offset at, Color color, int drops) {
    final paint = Paint()..color = color.withValues(alpha: 0.18);
    for (var i = 0; i < drops; i++) {
      final a = i * 2.4;
      final d = 8.0 + (i * 11) % 38;
      canvas.drawCircle(
        at + Offset(math.cos(a) * d, math.sin(a) * d * 0.6),
        1.5 + (i % 3) * 1.4,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ColombiaPainter old) =>
      old.t != t || old.wide != wide || old.accent != accent;
}

/// Murales de béisbol: bate, pelota con costuras, arco de ocho estrellas.
class VenezuelaPainter extends CustomPainter {
  const VenezuelaPainter({
    required this.t,
    required this.wide,
    required this.accent,
  });

  final double t;
  final bool wide;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint()..colorFilter = _boost);
    final left = wide ? 0.0 : size.width * 0.5;
    final width = size.width - left;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(left, 0, width, size.height));

    // Bandas horizontales tricolor a lo alto, en esquina superior.
    final drift = math.sin(t * math.pi * 2) * 8;
    final bandHeight = size.height * 0.07;
    final bands = [_yellow, _blue, _red];
    for (var i = 0; i < bands.length; i++) {
      final path = Path()
        ..moveTo(left + width * 0.35, bandHeight * i + 8 + drift)
        ..lineTo(left + width, bandHeight * i - 34 + drift)
        ..lineTo(left + width, bandHeight * (i + 1) - 34 + drift)
        ..lineTo(left + width * 0.35, bandHeight * (i + 1) + 8 + drift);
      canvas.drawPath(path, Paint()..color = bands[i].withValues(alpha: 0.085));
    }

    // Arco de ocho estrellas.
    final center = Offset(left + width * 0.78, size.height * 0.34);
    for (var i = 0; i < 8; i++) {
      final a = math.pi + (i / 7) * math.pi;
      final p = center + Offset(math.cos(a), math.sin(a)) * (width * 0.16);
      final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2 + i * 0.7);
      _star(
        canvas,
        p,
        7 + pulse * 2,
        LakraColors.paper.withValues(alpha: 0.07 + pulse * 0.07),
      );
    }

    // Pelota de béisbol con costuras, rotando suave.
    _baseball(
      canvas,
      Offset(left + width * 0.3, size.height * 0.8),
      46,
      -t * math.pi * 2,
    );

    // Bate inclinado.
    canvas.save();
    canvas.translate(left + width * 0.72, size.height * 0.8);
    canvas.rotate(-0.62 + math.sin(t * math.pi * 2) * 0.03);
    final bat = Path()
      ..moveTo(-8, -130)
      ..quadraticBezierTo(-14, -20, -4, 80)
      ..lineTo(4, 80)
      ..quadraticBezierTo(14, -20, 8, -130)
      ..close();
    canvas.drawPath(bat, Paint()..color = _yellow.withValues(alpha: 0.1));
    canvas.drawPath(
      bat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = _yellow.withValues(alpha: 0.22),
    );
    canvas.restore();

    // Rótulo estilo tag.
    final tag = TextPainter(
      text: TextSpan(
        text: 'HOME RUN',
        style: TextStyle(
          fontFamily: LakraFonts.poster,
          fontSize: 38,
          fontWeight: FontWeight.w700,
          color: _red.withValues(alpha: 0.2),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(left + width * 0.46, size.height * 0.62);
    canvas.rotate(-0.08);
    tag.paint(canvas, Offset.zero);
    canvas.restore();
    canvas.restore();
    canvas.restore();
  }

  void _star(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.42;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _baseball(Canvas canvas, Offset c, double r, double spin) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(spin);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()..color = LakraColors.paper.withValues(alpha: 0.08),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = LakraColors.paper.withValues(alpha: 0.22);
    canvas.drawCircle(Offset.zero, r, line);
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _red.withValues(alpha: 0.4);
    for (final side in [-1.0, 1.0]) {
      final path = Path()..moveTo(side * r * 0.55, -r * 0.8);
      path.quadraticBezierTo(side * r * 0.95, 0, side * r * 0.55, r * 0.8);
      canvas.drawPath(path, seam);
      for (var i = -3; i <= 3; i++) {
        final y = i * r * 0.22;
        final x = side * r * (0.85 - (y.abs() / r) * 0.35);
        canvas.drawLine(Offset(x, y), Offset(x - side * 7, y + 3), seam);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant VenezuelaPainter old) =>
      old.t != t || old.wide != wide || old.accent != accent;
}
