import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/lakra_colors.dart';
import '../theme/motion.dart';

/// Valores pseudoaleatorios estables a partir de un texto (id de juego, etc.),
/// para que cada cartel conserve siempre su inclinación y tamaño.
class Jitter {
  Jitter(String seed) : _state = _hash(seed);

  int _state;

  static int _hash(String text) {
    var h = 2166136261;
    for (final unit in text.codeUnits) {
      h = ((h ^ unit) * 16777619) & 0x7fffffff;
    }
    return h == 0 ? 1 : h;
  }

  double next() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }

  /// Número en [min, max].
  double range(double min, double max) => min + (max - min) * next();
}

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
    canvas.drawRect(rect, Paint()..color = const Color(0xFF15120C));
    final mortarGrain = Paint();
    for (var i = 0; i < (size.width * size.height / 2600).clamp(80, 900); i++) {
      mortarGrain.color = Colors.white.withValues(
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
      ..color = Colors.black.withValues(alpha: 0.6);
    final sideShadow = Paint()
      ..strokeWidth = 1.6
      ..color = Colors.black.withValues(alpha: 0.38);
    final pit = Paint();
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black.withValues(alpha: 0.7);
    final crackLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = Colors.white.withValues(alpha: 0.08);
    final chip = Paint()..color = const Color(0xFF15120C);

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
                const Color(0xFF2E1D12),
                const Color(0xFF412818),
                rnd.next(),
              )!
            : pick < 0.2
            ? const Color(0xFF17140C)
            : Color.lerp(
                const Color(0xFF1F1B0D),
                const Color(0xFF38331A),
                rnd.next(),
              )!;

        // Cuanta más cerca del foco, más luz recibe.
        final light = (1 - (r.center - lamp).distance / reach).clamp(0.0, 1.0);
        final lit = Color.lerp(
          base,
          const Color(0xFF9E9656),
          light * light * 0.42,
        )!;
        final top = Color.lerp(lit, Colors.white, 0.04 + 0.1 * light)!;
        final bottom = Color.lerp(lit, Colors.black, 0.55)!;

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
        bevel.color = Colors.white.withValues(alpha: 0.05 + 0.2 * light);
        canvas.drawLine(
          Offset(r.left + 2.5, r.top + 0.9),
          Offset(r.right - 2.5, r.top + 0.9),
          bevel,
        );
        bevel.color = Colors.white.withValues(alpha: 0.03 + 0.12 * light);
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
              ? Colors.black.withValues(alpha: rnd.range(0.18, 0.42))
              : Colors.white.withValues(alpha: rnd.range(0.04, 0.1));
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
                  (darker ? Colors.black : Colors.white).withValues(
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
                  Colors.black.withValues(alpha: rnd.range(0.2, 0.38)),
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
              Colors.black.withValues(alpha: rnd.range(0.22, 0.36)),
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
              const Color(0xFFE9E3CF).withValues(alpha: rnd.range(0.05, 0.09)),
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
          ..color = const Color(
            0xFFE6DDC4,
          ).withValues(alpha: rnd.range(0.07, 0.15)),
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
            const Color(0xFFD9D06A).withValues(alpha: 0.4),
            const Color(0xFFC8C25A).withValues(alpha: 0.12),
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
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
          stops: const [0.38, 1],
        ).createShader(rect),
    );
  }

  static double _cos(double a) => math.cos(a);
  static double _sin(double a) => math.sin(a);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Hoja de papel con fibras, manchas, dobleces y viñeta.
class PaperPainter extends CustomPainter {
  const PaperPainter({this.seed = 'paper', this.color = LakraColors.paper});

  final String seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = color);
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
              const Color(0xFF9A7B3F).withValues(alpha: rnd.range(0.03, 0.08)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
    final speck = Paint();
    for (var i = 0; i < (size.width * size.height / 900).clamp(40, 600); i++) {
      speck.color = LakraColors.ink.withValues(alpha: rnd.range(0.03, 0.1));
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.3, 1.0),
        speck,
      );
    }
    final fold = Paint()
      ..color = LakraColors.ink.withValues(alpha: 0.05)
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
          colors: [Colors.transparent, LakraColors.ink.withValues(alpha: 0.12)],
          stops: const [0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant PaperPainter old) =>
      old.seed != seed || old.color != color;
}

/// Hoja de papel que envuelve a [child].
class PaperSheet extends StatelessWidget {
  const PaperSheet({
    super.key,
    required this.child,
    this.seed = 'sheet',
    this.padding = const EdgeInsets.all(18),
    this.angle = 0,
    this.radius = 3,
    this.shadow = true,
  });

  final Widget child;
  final String seed;
  final EdgeInsets padding;
  final double angle;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: shadow ? paperShadow : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: CustomPaint(
            painter: PaperPainter(seed: seed),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Sombra de reposo en tres capas: contacto (pegado a la pared), principal y
/// ambiente. El foco está arriba a la derecha, así que cae hacia abajo a la
/// izquierda.
const paperShadow = [
  BoxShadow(
    color: Color(0x8C000000),
    blurRadius: 2.5,
    offset: Offset(-1.5, 2.5),
  ),
  BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(-5, 11)),
  BoxShadow(color: Color(0x40000000), blurRadius: 34, offset: Offset(-10, 24)),
];

/// Sombra de un elemento levantado de la pared (al pasar el cursor o
/// enfocarlo): más lejana, más amplia y más difusa.
const liftedShadow = [
  BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(-2, 4)),
  BoxShadow(color: Color(0x99000000), blurRadius: 26, offset: Offset(-12, 26)),
  BoxShadow(color: Color(0x59000000), blurRadius: 56, offset: Offset(-20, 46)),
];

/// Recorta el borde inferior con un rasgado irregular.
class TornEdgeClipper extends CustomClipper<Path> {
  const TornEdgeClipper({this.seed = 'torn', this.depth = 7});

  final String seed;
  final double depth;

  @override
  Path getClip(Size size) {
    final rnd = Jitter(seed);
    final path = Path()..moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - depth);
    var x = size.width;
    while (x > 0) {
      x -= rnd.range(6, 16);
      path.lineTo(math.max(x, 0), size.height - rnd.range(0, depth));
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant TornEdgeClipper old) =>
      old.seed != seed || old.depth != depth;
}

/// Tira de cinta adhesiva semitransparente.
class Tape extends StatelessWidget {
  const Tape({
    super.key,
    this.width = 64,
    this.height = 20,
    this.angle = -0.08,
    this.color = LakraColors.tape,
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
                color: LakraColors.ink.withValues(alpha: 0.28),
                width: 1,
              ),
            ),
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.25),
                Colors.transparent,
                Colors.white.withValues(alpha: 0.18),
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

/// Titular de cartel: Impact con contorno de tinta y sombra desplazada.
class StencilText extends StatelessWidget {
  const StencilText(
    this.text, {
    super.key,
    this.size = 28,
    this.color = LakraColors.ink,
    this.outline,
    this.shadow,
    this.maxLines,
    this.align,
    this.letterSpacing = 1,
  });

  final String text;
  final double size;
  final Color color;
  final Color? outline;
  final Color? shadow;
  final int? maxLines;
  final TextAlign? align;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: LakraFonts.poster,
      fontSize: size,
      height: 1.0,
      letterSpacing: letterSpacing,
    );
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    return Stack(
      children: [
        if (shadow != null)
          Transform.translate(
            offset: Offset(-size * 0.045, size * 0.075),
            child: Text(
              text,
              maxLines: maxLines,
              overflow: overflow,
              textAlign: align,
              style: base.copyWith(color: shadow),
            ),
          ),
        if (outline != null)
          Text(
            text,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: align,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = size * 0.14
                ..strokeJoin = StrokeJoin.round
                ..color = outline!,
            ),
          ),
        Text(
          text,
          maxLines: maxLines,
          overflow: overflow,
          textAlign: align,
          style: base.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Nota escrita a mano con marcador.
class MarkerText extends StatelessWidget {
  const MarkerText(
    this.text, {
    super.key,
    this.size = 16,
    this.color = LakraColors.ink,
    this.maxLines,
    this.align,
    this.height = 1.15,
  });

  final String text;
  final double size;
  final Color color;
  final int? maxLines;
  final TextAlign? align;
  final double height;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    textAlign: align,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: LakraFonts.marker,
      fontSize: size,
      color: color,
      height: height,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Pegatina troquelada: borde blanco, contorno de tinta y sombra.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.fill = LakraColors.yellow,
    this.angle = 0,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.circle = false,
  });

  final Widget child;
  final Color fill;
  final double angle;
  final double radius;
  final EdgeInsets padding;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final shape = circle ? BoxShape.circle : BoxShape.rectangle;
    final outerRadius = circle ? null : BorderRadius.circular(radius + 4);
    final innerRadius = circle ? null : BorderRadius.circular(radius);
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: shape,
          borderRadius: outerRadius,
          border: Border.all(color: LakraColors.ink, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 3,
              offset: Offset(-1.5, 3),
            ),
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 12,
              offset: Offset(-4, 9),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              shape: shape,
              borderRadius: innerRadius,
              border: Border.all(color: LakraColors.ink, width: 2),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Elevación al pasar el cursor: el widget se endereza, sube y crece un poco.
class LiftOnHover extends ConsumerStatefulWidget {
  const LiftOnHover({
    super.key,
    required this.builder,
    this.lift = 8,
    this.scale = 1.05,
    this.straighten = true,
    this.pressedScale = 0.96,
    this.tilt = 0,
  });

  final Widget Function(BuildContext context, bool hovered, bool pressed)
  builder;
  final double lift;
  final double scale;
  final bool straighten;
  final double pressedScale;

  /// Inclinación máxima (radianes) hacia el cursor, con perspectiva. 0 = sin
  /// inclinación.
  final double tilt;

  @override
  ConsumerState<LiftOnHover> createState() => _LiftOnHoverState();
}

class _LiftOnHoverState extends ConsumerState<LiftOnHover> {
  bool _hovered = false;
  bool _pressed = false;
  Offset _pointer = Offset.zero;

  void _track(PointerHoverEvent event) {
    final size = context.size;
    if (widget.tilt == 0 || size == null || size.isEmpty) return;
    setState(() {
      _pointer = Offset(
        (event.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (event.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(reduceMotionProvider);
    final dy = still || !_hovered ? 0.0 : -widget.lift;
    final scale = _pressed
        ? widget.pressedScale
        : (_hovered && !still ? widget.scale : 1.0);
    final tilt = still || !_hovered ? Offset.zero : _pointer * widget.tilt;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onHover: _track,
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
        _pointer = Offset.zero;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: Motion.medium,
          curve: Curves.easeOutBack,
          transformAlignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..translateByDouble(0.0, dy, 0.0, 1.0)
            ..rotateX(-tilt.dy)
            ..rotateY(tilt.dx)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          child: widget.builder(context, _hovered, _pressed),
        ),
      ),
    );
  }
}

/// Botón-pegatina redondo con icono.
class StickerButton extends StatelessWidget {
  const StickerButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.label,
    this.fill = LakraColors.yellow,
    this.angle = 0,
    this.foreground = LakraColors.ink,
    this.size = 40,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? label;
  final Color fill;
  final double angle;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    final content = label != null
        ? Text(
            label!,
            style: TextStyle(
              fontFamily: LakraFonts.poster,
              fontSize: 15,
              color: foreground,
              letterSpacing: 1,
            ),
          )
        : Icon(icon, color: foreground, size: size * 0.5);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: LiftOnHover(
          lift: 4,
          builder: (context, hovered, _) => GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: Sticker(
              fill: fill,
              angle: hovered ? 0 : angle,
              circle: label == null,
              padding: label == null
                  ? EdgeInsets.all(size * 0.2)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tira de rotuladora: fondo negro, texto mono blanco.
class LabelStrip extends StatelessWidget {
  const LabelStrip(
    this.text, {
    super.key,
    this.color = LakraColors.ink,
    this.foreground = Colors.white,
    this.size = LakraText.caption,
    this.angle = 0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  });

  final String text;
  final Color color;
  final Color foreground;
  final double size;
  final double angle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 4,
              offset: Offset(-1.5, 3),
            ),
          ],
        ),
        child: Padding(
          padding: padding,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: LakraFonts.label,
              fontWeight: FontWeight.w700,
              fontSize: size,
              color: foreground,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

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

/// Se "pega" con un pequeño rebote y se endereza, con retardo escalonado.
class PasteIn extends ConsumerWidget {
  const PasteIn({
    super.key,
    required this.index,
    required this.child,
    this.startAngle = 0.07,
    this.stepMs = 40,
    this.maxSteps = 16,
  });

  final int index;
  final Widget child;
  final double startAngle;
  final int stepMs;
  final int maxSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still =
        ref.watch(reduceMotionProvider) ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (still) return child;

    final delay = index.clamp(0, maxSteps) * stepMs;
    const run = 420;
    final total = run + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -26 * (1 - v)),
          child: Transform.rotate(
            angle: startAngle * (1 - v),
            child: Transform.scale(scale: 1.18 - 0.18 * v, child: child),
          ),
        ),
      ),
    );
  }
}

/// Persiana de papel que se rasga: el borde inferior es irregular.
class TornStrip extends StatelessWidget {
  const TornStrip({
    super.key,
    required this.child,
    this.seed = 'strip',
    this.color = LakraColors.paper,
    this.depth = 8,
  });

  final Widget child;
  final String seed;
  final Color color;
  final double depth;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: ClipPath(
        clipper: TornEdgeClipper(seed: seed, depth: depth),
        child: CustomPaint(
          painter: PaperPainter(seed: seed, color: color),
          child: Padding(
            padding: EdgeInsets.only(bottom: depth),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Parpadeo suave para marcadores de posición mientras algo carga.
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});

  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
    child: widget.child,
  );
}

/// Color crema de los textos sobre el ladrillo.
const gritCream = Color(0xFFF1E9C9);

/// Botón de menú de calle: círculo oscuro con borde crema que se rellena al
/// pasar el cursor. Con [label] se convierte en una etiqueta rectangular.
class GritButton extends StatelessWidget {
  const GritButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.label,
    this.selected = false,
    this.size = 42,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? label;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: LiftOnHover(
          lift: 3,
          scale: 1.08,
          builder: (context, hovered, _) {
            final filled = hovered || selected;
            final fg = filled ? const Color(0xFF14110B) : gritCream;
            final content = label != null
                ? Text(
                    label!,
                    style: TextStyle(
                      fontFamily: LakraFonts.poster,
                      fontSize: 16,
                      letterSpacing: 1.2,
                      color: fg,
                    ),
                  )
                : Icon(icon, size: size * 0.5, color: fg);
            return GestureDetector(
              onTap: onPressed,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: size,
                width: label == null ? size : null,
                child: AnimatedContainer(
                  duration: Motion.fast,
                  padding: label == null
                      ? null
                      : const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: label == null ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: label == null
                        ? null
                        : BorderRadius.circular(2),
                    color: filled
                        ? gritCream
                        : Colors.black.withValues(alpha: 0.5),
                    border: Border.all(color: gritCream, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xA6000000),
                        blurRadius: 2.5,
                        offset: Offset(-1, 2.5),
                      ),
                      BoxShadow(
                        color: Color(0x80000000),
                        blurRadius: 14,
                        offset: Offset(-4, 9),
                      ),
                    ],
                  ),
                  child: content,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Título grande de sección: stencil crema envejecido con contorno oscuro.
class GrungeTitle extends StatelessWidget {
  const GrungeTitle(this.text, {super.key, this.size = 58});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.012,
      child: Stack(
        children: [
          StencilText(
            text,
            size: size,
            color: Colors.transparent,
            outline: const Color(0xFF0E0C08),
            shadow: Colors.black.withValues(alpha: 0.55),
            letterSpacing: 3,
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF8DA), Color(0xFFE9DDA6), Color(0xFFB9A96A)],
            ).createShader(rect),
            child: StencilText(
              text,
              size: size,
              color: Colors.white,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Marco de rotulador que se dibuja a mano al aparecer.
class DrawnMarker extends ConsumerWidget {
  const DrawnMarker({
    super.key,
    required this.color,
    required this.seed,
    this.width = 4,
  });

  final Color color;
  final String seed;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still = ref.watch(reduceMotionProvider);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        painter: MarkerOutline(
          color: color,
          seed: seed,
          width: width,
          progress: value,
        ),
      ),
    );
  }
}

/// Al abrir el programa, la luz del foco tarda en encenderse y parpadea,
/// como un fluorescente viejo. Es una capa oscura que se aparta sola.
class LightsOnOverlay extends ConsumerStatefulWidget {
  const LightsOnOverlay({super.key});

  @override
  ConsumerState<LightsOnOverlay> createState() => _LightsOnOverlayState();
}

class _LightsOnOverlayState extends ConsumerState<LightsOnOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  late final Animation<double> _dark = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.96), weight: 12),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 0.3), weight: 6),
    TweenSequenceItem(tween: Tween(begin: 0.3, end: 0.85), weight: 5),
    TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.12), weight: 7),
    TweenSequenceItem(tween: Tween(begin: 0.12, end: 0.55), weight: 5),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.55,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
  ]).animate(_controller);

  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _done = true);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(reduceMotionProvider)) {
        setState(() => _done = true);
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _dark,
        builder: (context, _) =>
            ColoredBox(color: Colors.black.withValues(alpha: _dark.value)),
      ),
    );
  }
}
