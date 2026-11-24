import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game.dart';
import '../theme/lakra_colors.dart';
import '../theme/motion.dart';
import 'cover_art.dart';
import 'paper_kit.dart';

/// Panel de la derecha: una persiana metálica iluminada por un foco, donde el
/// juego enfocado aparece en grande. Al cambiar de juego la persiana "sube".
class FeaturedDoor extends StatelessWidget {
  const FeaturedDoor({
    super.key,
    required this.game,
    required this.accent,
    required this.onPlay,
    required this.onDetails,
    required this.onToggleFavorite,
  });

  final Game game;
  final Color accent;
  final VoidCallback onPlay;
  final VoidCallback onDetails;
  final VoidCallback onToggleFavorite;

  static const _cream = Color(0xFFF1E9C9);
  static const _orange = Color(0xFFF28C28);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 26, 22),
      child: Column(
        children: [
          const _Lamp(),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF8E8A55), width: 5),
                color: const Color(0xFF2D2E18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xB3000000),
                    blurRadius: 6,
                    offset: Offset(-3, 6),
                  ),
                  BoxShadow(
                    color: Color(0xCC000000),
                    blurRadius: 42,
                    offset: Offset(-16, 30),
                  ),
                ],
              ),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const RepaintBoundary(
                      child: CustomPaint(painter: _ShutterPainter()),
                    ),
                    AnimatedSwitcher(
                      duration: Motion.slow,
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) => SizeTransition(
                        sizeFactor: animation,
                        axisAlignment: 1,
                        child: child,
                      ),
                      child: _content(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    return KeyedSubtree(
      key: ValueKey(game.id),
      // SizeTransition alinea a la izquierda: se fuerza el ancho completo para
      // que el contenido quede centrado bajo la luz.
      child: SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            key: const Key('featured-door-content'),
            width: 340,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Stagger(
                    delayMs: 0,
                    fromOffset: const Offset(0, -60),
                    fromAngle: -0.25,
                    fromScale: 0.7,
                    child: _cover(),
                  ),
                  const SizedBox(height: 20),
                  _Stagger(
                    delayMs: 90,
                    child: StencilText(
                      game.displayName.toUpperCase(),
                      size: 40,
                      maxLines: 2,
                      align: TextAlign.center,
                      color: _cream,
                      outline: const Color(0xFF14110B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _Stagger(
                    delayMs: 170,
                    fromOffset: const Offset(-40, 0),
                    child: Transform.rotate(
                      angle: -0.04,
                      child: Text(
                        game.platform.label.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: LakraFonts.marker,
                          fontWeight: FontWeight.w900,
                          fontSize: 26,
                          color: _orange,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              offset: Offset(-1.5, 2.5),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Stagger(
                    delayMs: 240,
                    child: Text(
                      _blurb(),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: LakraFonts.poster,
                        fontSize: 18,
                        height: 1.15,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _Stagger(
                    delayMs: 320,
                    fromScale: 0.6,
                    fromOffset: Offset.zero,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        LiftOnHover(
                          lift: 5,
                          scale: 1.06,
                          builder: (context, hovered, _) => GestureDetector(
                            onTap: onPlay,
                            behavior: HitTestBehavior.opaque,
                            child: Semantics(
                              button: true,
                              label: 'Jugar',
                              child: Sticker(
                                fill: LakraColors.red,
                                angle: hovered ? 0 : -0.04,
                                radius: 5,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 6,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.play_arrow_rounded,
                                      size: 28,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 4),
                                    StencilText(
                                      'JUGAR',
                                      size: 26,
                                      color: Colors.white,
                                      letterSpacing: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        StickerButton(
                          tooltip: game.isFavorite
                              ? 'Quitar de favoritos'
                              : 'Marcar favorito',
                          icon: game.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          onPressed: onToggleFavorite,
                          fill: game.isFavorite
                              ? LakraColors.yellow
                              : Colors.white,
                          angle: 0.1,
                        ),
                        StickerButton(
                          tooltip: 'Ver la ficha completa',
                          label: 'FICHA',
                          onPressed: onDetails,
                          fill: Colors.white,
                          angle: -0.05,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _blurb() {
    if (game.description.trim().isNotEmpty) return game.description.trim();
    if (game.tags.isNotEmpty) return game.tags.take(4).join(' · ');
    return 'Listo para jugar. Elige JUGAR y que empiece la pelea.';
  }

  Widget _cover() {
    final image = coverProviderFor(game, cacheWidth: 520);
    final fallback = Center(
      child: Icon(game.platform.icon, size: 60, color: Colors.white),
    );
    return SizedBox(
      width: 210,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: -0.035,
            child: DecoratedBox(
              decoration: const BoxDecoration(boxShadow: liftedShadow),
              child: ClipRect(
                child: CustomPaint(
                  painter: PaperPainter(
                    seed: 'door:${game.id}',
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: game.platform.color.withValues(alpha: 0.6),
                          border: Border.all(
                            color: LakraColors.ink,
                            width: 1.4,
                          ),
                        ),
                        child: image == null
                            ? fallback
                            : CoverArt(image: image, fallback: fallback),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(top: -12, left: 62, child: Tape(width: 74)),
        ],
      ),
    );
  }
}

/// Foco colgado sobre la persiana, con su cono de luz.
class _Lamp extends StatelessWidget {
  const _Lamp();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 34,
    width: double.infinity,
    child: Center(
      child: Container(
        width: 110,
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0xFFE9E6D2),
          border: Border.all(color: const Color(0xFF8E8A55), width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAAF3EDB1),
              blurRadius: 36,
              spreadRadius: 6,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Lamas horizontales de la persiana con luz desde arriba.
class _ShutterPainter extends CustomPainter {
  const _ShutterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8B8A4C), Color(0xFF4A4A28), Color(0xFF1F2010)],
        ).createShader(rect),
    );
    const slat = 26.0;
    final line = Paint()
      ..color = const Color(0xFF14110B).withValues(alpha: 0.55)
      ..strokeWidth = 2;
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1.5;
    for (var y = slat; y < size.height; y += slat) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      canvas.drawLine(Offset(0, y + 2), Offset(size.width, y + 2), light);
    }
    final rnd = Jitter('shutter');
    final grit = Paint();
    for (var i = 0; i < 260; i++) {
      grit.color = Colors.black.withValues(alpha: rnd.range(0.05, 0.16));
      canvas.drawCircle(
        Offset(rnd.range(0, size.width), rnd.range(0, size.height)),
        rnd.range(0.5, 1.6),
        grit,
      );
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1.1),
          radius: 1.1,
          colors: [
            const Color(0xFFF3EDB1).withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Entrada escalonada de cada pieza de la persiana al cambiar de juego.
class _Stagger extends ConsumerWidget {
  const _Stagger({
    required this.delayMs,
    required this.child,
    this.fromOffset = const Offset(0, 26),
    this.fromAngle = 0,
    this.fromScale = 1,
  });

  final int delayMs;
  final Widget child;
  final Offset fromOffset;
  final double fromAngle;
  final double fromScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(reduceMotionProvider)) return child;
    const run = 520;
    final total = run + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: fromOffset * (1 - v),
          child: Transform.rotate(
            angle: fromAngle * (1 - v),
            child: Transform.scale(
              scale: fromScale + (1 - fromScale) * v,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
