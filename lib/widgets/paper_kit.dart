import 'dart:math' as math;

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

/// Pared de ladrillo de noche: ladrillos irregulares, manchas, grano y un foco
/// de luz verdosa que cae desde arriba a la derecha.
class WallPainter extends CustomPainter {
  const WallPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFF14110B));
    const brickW = 86.0;
    const brickH = 34.0;
    final rnd = Jitter('brick-wall');
    final brick = Paint();
    for (var row = 0; row * brickH < size.height + brickH; row++) {
      final offset = row.isOdd ? -brickW / 2 : 0.0;
      for (var col = 0; col * brickW + offset < size.width; col++) {
        final tone = rnd.next();
        brick.color = Color.lerp(
          const Color(0xFF211E0E),
          const Color(0xFF3F3C1D),
          tone,
        )!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              col * brickW + offset + 1.5,
              row * brickH + 1.5,
              brickW - 3,
              brickH - 3,
            ),
            const Radius.circular(2),
          ),
          brick,
        );
      }
    }
    // Manchas de humedad que gotean desde arriba.
    for (var i = 0; i < 9; i++) {
      final x = rnd.range(0, size.width);
      final h = rnd.range(size.height * 0.2, size.height * 0.6);
      canvas.drawRect(
        Rect.fromLTWH(x, 0, rnd.range(18, 46), h),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withValues(alpha: 0.28), Colors.transparent],
          ).createShader(Rect.fromLTWH(x, 0, 40, h)),
      );
    }
    // Luz del foco.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.55, -1.05),
          radius: 0.95,
          colors: [
            const Color(0xFFC8C25A).withValues(alpha: 0.42),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
    // Viñeta.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
          stops: const [0.5, 1],
        ).createShader(rect),
    );
    final grain = Paint();
    for (var i = 0; i < 600; i++) {
      grain.color = Colors.white.withValues(alpha: rnd.range(0.02, 0.07));
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.4, 1.3),
        grain,
      );
    }
  }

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

const paperShadow = [
  BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(3, 5)),
  BoxShadow(color: Color(0x22000000), blurRadius: 2, offset: Offset(1, 1)),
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
            offset: Offset(size * 0.06, size * 0.06),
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
              color: Color(0x55000000),
              blurRadius: 5,
              offset: Offset(2, 3),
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
  });

  final Widget Function(BuildContext context, bool hovered, bool pressed)
  builder;
  final double lift;
  final double scale;
  final bool straighten;
  final double pressedScale;

  @override
  ConsumerState<LiftOnHover> createState() => _LiftOnHoverState();
}

class _LiftOnHoverState extends ConsumerState<LiftOnHover> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(reduceMotionProvider);
    final dy = still || !_hovered ? 0.0 : -widget.lift;
    final scale = _pressed
        ? widget.pressedScale
        : (_hovered && !still ? widget.scale : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Curves.easeOutBack,
          transformAlignment: Alignment.center,
          transform: Matrix4.identity()
            ..translateByDouble(0.0, dy, 0.0, 1.0)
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
              color: Color(0x44000000),
              blurRadius: 3,
              offset: Offset(1, 2),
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
  });

  final Color color;
  final String seed;
  final double width;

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
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MarkerOutline old) =>
      old.color != color || old.seed != seed || old.width != width;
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
            color: Color(0x4D000000),
            blurRadius: 10,
            offset: Offset(0, 6),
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
                        color: Color(0x88000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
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
