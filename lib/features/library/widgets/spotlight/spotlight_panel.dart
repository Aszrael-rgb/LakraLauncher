import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/animations/reveal_in.dart';
import 'package:lakra_launcher/shared/animations/spray_underline.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';
import 'package:lakra_launcher/theme/components/spotlight_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Panel del juego enfocado: su portada ocupa todo el panel y se funde hacia
/// abajo con el negro; encima van el nombre, los datos y las acciones. Al
/// cambiar de juego la portada se asienta (zoom suave) y cada línea de texto
/// sube desde detrás de una máscara, una tras otra.
class SpotlightPanel extends StatelessWidget {
  const SpotlightPanel({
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
      padding: const EdgeInsets.fromLTRB(8, 8, 32, 16),
      // Marco del color de la mascota alrededor del panel.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SpotlightStyle.border,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: SpotlightStyle.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    switchInCurve: Curves.easeOut,
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: [
                        if (previous.isNotEmpty) previous.last,
                        ?current,
                      ],
                    ),
                    child: _Backdrop(
                      key: ValueKey('bg:${game.id}'),
                      game: game,
                    ),
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            SpotlightStyle.fade,
                            SpotlightStyle.fade,
                            SpotlightStyle.fadeClear,
                          ],
                          stops: [0, 0.3, 0.78],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(30, 20, 30, 28),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: _Content(
                          key: ValueKey('content:${game.id}'),
                          game: game,
                          accent: accent,
                          onPlay: onPlay,
                          onDetails: onDetails,
                          onToggleFavorite: onToggleFavorite,
                        ),
                      ),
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
}

/// Portada a pantalla completa del panel, con un acercamiento lento que se
/// asienta al aparecer.
class _Backdrop extends StatelessWidget {
  const _Backdrop({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final image = coverProviderFor(game, cacheWidth: 720);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        color: SpotlightStyle.background,
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.2,
          colors: [
            SpotlightStyle.platform.withValues(alpha: 0.28),
            SpotlightStyle.background,
          ],
        ),
      ),
    );
    if (image == null) return fallback;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.1, end: 1.0),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeOutExpo,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.topCenter,
        child: child,
      ),
      child: CoverArt(image: image, fallback: fallback),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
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

  static const _width = 400.0;

  double get _titleSize {
    final length = game.displayName.length;
    return length > 34
        ? 36
        : length > 22
        ? 46
        : 58;
  }

  @override
  Widget build(BuildContext context) {
    final name = game.displayName;
    final description = game.description.trim();
    final hours = game.playTimeSeconds / 3600;
    return SizedBox(
      width: _width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MaskedReveal(
            child: Text(
              game.platform.label.toUpperCase(),
              style: TextStyle(
                fontFamily: LakraFonts.label,
                fontSize: LakraText.caption,
                letterSpacing: 3.2,
                fontWeight: FontWeight.w700,
                color: SpotlightStyle.platform,
              ),
            ),
          ),
          const SizedBox(height: 8),
          MaskedReveal(
            delay: const Duration(milliseconds: 60),
            child: Text(
              name.toUpperCase(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: LakraFonts.poster,
                fontWeight: FontWeight.w900,
                fontSize: _titleSize,
                height: 1.02,
                letterSpacing: 0.6,
                color: SpotlightStyle.title,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SprayUnderline(
            active: true,
            color: accent,
            width: 84,
            thickness: 5,
            dripLength: 14,
          ),
          if (game.tags.isNotEmpty || game.playTimeSeconds > 0) ...[
            const SizedBox(height: 6),
            MaskedReveal(
              delay: const Duration(milliseconds: 120),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in game.tags.take(3)) _Chip(tag),
                  if (game.playTimeSeconds > 0)
                    _Chip(
                      '${hours < 10 ? hours.toStringAsFixed(1) : hours.round()} h jugadas',
                    ),
                ],
              ),
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 14),
            MaskedReveal(
              delay: const Duration(milliseconds: 180),
              child: Text(
                description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: LakraFonts.serif,
                  fontSize: 17,
                  height: 1.35,
                  color: SpotlightStyle.description,
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          RevealIn(
            rise: 14,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LiftOnHover(
                  lift: 2,
                  scale: 1.03,
                  builder: (context, hovered, _) => GestureDetector(
                    onTap: onPlay,
                    behavior: HitTestBehavior.opaque,
                    child: Semantics(
                      button: true,
                      label: 'Jugar',
                      child: PlayStamp(
                        angle: 0,
                        radius: 0,
                        glow: hovered,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 10,
                        ),
                        iconSize: 30,
                        gap: 6,
                        textSize: 26,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ),
                _GhostButton(
                  tooltip: game.isFavorite
                      ? 'Quitar de favoritos'
                      : 'Marcar favorito',
                  iconBuilder: (hovered) => Icon(
                    game.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 32,
                    color: hovered
                        ? SpotlightStyle.ghostHoverText
                        : game.isFavorite
                        ? SpotlightStyle.favoriteOn
                        : SpotlightStyle.favoriteOff,
                  ),
                  onPressed: onToggleFavorite,
                ),
                _GhostButton(
                  tooltip: 'Ver la ficha completa',
                  label: 'FICHA',
                  onPressed: onDetails,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(
        color: SpotlightStyle.ghostBorder.withValues(alpha: 0.4),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: LakraFonts.label,
          fontWeight: FontWeight.w600,
          fontSize: LakraText.micro,
          letterSpacing: 0.6,
          color: SpotlightStyle.meta,
        ),
      ),
    ),
  );
}

/// Botón de contorno: se rellena de hueso al pasar el cursor.
class _GhostButton extends StatelessWidget {
  const _GhostButton({
    required this.tooltip,
    required this.onPressed,
    this.iconBuilder,
    this.label,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Widget Function(bool hovered)? iconBuilder;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: LiftOnHover(
          lift: 2,
          scale: 1.04,
          builder: (context, hovered, _) => GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 52,
              width: label == null ? 52 : null,
              padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 22),
              decoration: BoxDecoration(
                color: hovered
                    ? SpotlightStyle.ghostHoverFill
                    : SpotlightStyle.background.withValues(alpha: 0.4),
                border: Border.all(
                  color: hovered
                      ? SpotlightStyle.ghostHoverFill
                      : SpotlightStyle.ghostBorder,
                  width: 1.4,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (label != null)
                    Text(
                      label!,
                      style: TextStyle(
                        fontFamily: LakraFonts.poster,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 2,
                        color: hovered
                            ? SpotlightStyle.ghostHoverText
                            : SpotlightStyle.favoriteOff,
                      ),
                    )
                  else if (iconBuilder case final build?)
                    build(hovered),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
