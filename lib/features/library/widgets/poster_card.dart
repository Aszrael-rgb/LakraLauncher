import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/features/library/widgets/desaturate.dart';
import 'package:lakra_launcher/shared/animations/drawn_marker.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/accent_colors.dart';
import 'package:lakra_launcher/theme/components/poster_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/shadows.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Tamaño base de un cartel en el tablero.
const posterBaseWidth = 168.0;

/// Cartel pegado en la pared: marco de papel, cinta, título a mano y
/// pegatinas. Cada juego conserva siempre su propia inclinación y tamaño.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.game,
    required this.accentColor,
    required this.onTap,
    required this.onEdit,
    required this.onToggleFavorite,
    this.selected = false,
    this.onRemove,
    this.width,
    this.dimmed = false,
  });

  final Game game;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onRemove;

  /// Ancho fijo del cartel (si es nulo se usa uno de tres tamaños).
  final double? width;

  /// Si es verdadero el cartel se ve gris hasta que se enfoca.
  final bool dimmed;

  /// Ancho de este cartel (hay tres tamaños para que parezca un collage).
  static double widthFor(Game game) {
    final r = Jitter('size:${game.id}').next();
    return posterBaseWidth *
        (r < 0.3
            ? 0.9
            : r < 0.75
            ? 1.0
            : 1.16);
  }

  static double tiltFor(Game game) =>
      Jitter('tilt:${game.id}').range(-0.05, 0.05);

  @override
  Widget build(BuildContext context) {
    final width = this.width ?? widthFor(game);
    final tilt = tiltFor(game) * (this.width == null ? 1 : 0.6);
    final tapeAngle = Jitter('tape:${game.id}').range(-0.2, 0.2);

    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: selected,
        label: '${game.displayName}, ${game.platform.label}',
        child: LiftOnHover(
          lift: 12,
          scale: 1.07,
          tilt: 0.16,
          builder: (context, hovered, _) {
            final lit = hovered || selected;
            return GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: Motion.medium,
                curve: Curves.easeOutBack,
                transformAlignment: Alignment.center,
                transform: Matrix4.rotationZ(lit ? tilt * 0.15 : tilt),
                width: width,
                child: Desaturate(
                  amount: dimmed && !lit ? 0 : 1,
                  // El giro y el filtro de color se aplican sobre una capa
                  // ya pintada.
                  child: RepaintBoundary(
                    child: _body(width, hovered, lit, tapeAngle),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(double width, bool hovered, bool lit, double tapeAngle) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: lit ? liftedShadow : paperShadow,
          ),
          // El cartel se pinta aparte de la sombra y del borde de selección.
          child: RepaintBoundary(
            child: ClipRect(
              child: CustomPaint(
                painter: PaperPainter(
                  seed: game.id,
                  color: PosterStyle.paper.withValues(alpha: 0.96),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 2 / 3,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: PosterStyle.border.withValues(alpha: 0.85),
                              width: 1.2,
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _art(),
                              Positioned(
                                left: 4,
                                bottom: 4,
                                child: AnimatedOpacity(
                                  opacity: lit ? 1 : 0,
                                  duration: Motion.fast,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      StickerButton(
                                        tooltip: 'Editar nombre y portada',
                                        icon: Icons.edit_outlined,
                                        onPressed: onEdit,
                                        fill: PosterStyle.editButton,
                                        size: 30,
                                      ),
                                      if (onRemove case final remove?) ...[
                                        const SizedBox(width: 4),
                                        StickerButton(
                                          tooltip: 'Quitar de la biblioteca',
                                          icon: Icons.close_rounded,
                                          onPressed: remove,
                                          fill: PosterStyle.removeButton,
                                          foreground: PosterStyle.removeIcon,
                                          size: 30,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      MarkerText(
                        game.displayName,
                        size: 16,
                        maxLines: 2,
                        height: 1.0,
                      ),
                      const SizedBox(height: 5),
                      LabelStrip(
                        game.platform.label.toUpperCase(),
                        color: game.platform.color,
                        size: LakraText.micro,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: -12,
          left: width / 2 - 34,
          child: IgnorePointer(child: Tape(angle: tapeAngle)),
        ),
        Positioned(
          top: -12,
          right: -12,
          child: StickerButton(
            tooltip: game.isFavorite
                ? 'Quitar de favoritos'
                : 'Marcar favorito',
            icon: game.isFavorite
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            onPressed: onToggleFavorite,
            fill: game.isFavorite
                ? PosterStyle.favoriteOn
                : PosterStyle.favoriteOff,
            angle: 0.2,
            size: 34,
          ),
        ),
        if (lit)
          Positioned.fill(
            left: -10,
            top: -10,
            right: -10,
            bottom: -10,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: DrawnMarker(
                  color: markerColorFor(accentColor),
                  seed: 'sel:${game.id}',
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _art() {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            game.platform.color.withValues(alpha: 0.85),
            game.platform.color.withValues(alpha: 0.45),
          ],
        ),
      ),
      child: Center(
        child: StencilText(
          game.displayName.isEmpty ? '?' : game.displayName[0].toUpperCase(),
          size: 72,
          color: PosterStyle.fallbackLetter.withValues(alpha: 0.9),
          shadow: PosterStyle.fallbackShadow.withValues(alpha: 0.4),
        ),
      ),
    );
    final provider = coverProviderFor(game, cacheWidth: 380);
    if (provider == null) return fallback;
    return CoverArt(image: provider, fallback: fallback);
  }
}
