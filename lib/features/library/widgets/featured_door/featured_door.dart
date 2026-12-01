import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/features/library/widgets/featured_door/door_entrance.dart';
import 'package:lakra_launcher/features/library/widgets/featured_door/door_lamp.dart';
import 'package:lakra_launcher/features/library/widgets/featured_door/shutter_painter.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/components/featured_door_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/shadows.dart';
import 'package:lakra_launcher/theme/typography.dart';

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 26, 22),
      child: Column(
        children: [
          const DoorLamp(),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: FeaturedDoorStyle.frame, width: 5),
                color: FeaturedDoorStyle.background,
                boxShadow: FeaturedDoorStyle.shadows,
              ),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const RepaintBoundary(
                      child: CustomPaint(painter: ShutterPainter()),
                    ),
                    AnimatedSwitcher(
                      duration: Motion.slow,
                      switchInCurve: Curves.easeOutCubic,
                      // Al barrer el muro con el cursor, solo queda debajo el
                      // juego anterior en vez de apilarse todos los recorridos.
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.center,
                        children: [
                          if (previous.isNotEmpty) previous.last,
                          ?current,
                        ],
                      ),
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
                  DoorEntrance(
                    delayMs: 0,
                    fromOffset: const Offset(0, -60),
                    fromAngle: -0.25,
                    fromScale: 0.7,
                    child: _cover(),
                  ),
                  const SizedBox(height: 20),
                  DoorEntrance(
                    delayMs: 90,
                    child: StencilText(
                      game.displayName.toUpperCase(),
                      size: 40,
                      maxLines: 2,
                      align: TextAlign.center,
                      color: FeaturedDoorStyle.title,
                      outline: FeaturedDoorStyle.titleOutline,
                    ),
                  ),
                  const SizedBox(height: 4),
                  DoorEntrance(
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
                          color: FeaturedDoorStyle.platform,
                          shadows: [
                            Shadow(
                              color: FeaturedDoorStyle.platformShadow,
                              offset: Offset(-1.5, 2.5),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DoorEntrance(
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
                        color: FeaturedDoorStyle.description,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DoorEntrance(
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
                              child: PlayStamp(
                                angle: hovered ? 0 : -0.04,
                                radius: 5,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 6,
                                ),
                                iconSize: 28,
                                gap: 4,
                                textSize: 26,
                                letterSpacing: 2,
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
                              ? FeaturedDoorStyle.favoriteOn
                              : FeaturedDoorStyle.favoriteOff,
                          angle: 0.1,
                        ),
                        StickerButton(
                          tooltip: 'Ver la ficha completa',
                          label: 'FICHA',
                          onPressed: onDetails,
                          fill: FeaturedDoorStyle.detailsButton,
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
      child: Icon(
        game.platform.icon,
        size: 60,
        color: FeaturedDoorStyle.posterIcon,
      ),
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
                    color: FeaturedDoorStyle.posterPaper,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: game.platform.color.withValues(alpha: 0.6),
                          border: Border.all(
                            color: FeaturedDoorStyle.posterBorder,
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
