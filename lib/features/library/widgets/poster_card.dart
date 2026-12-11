import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/animations/spray_corners.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/poster_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Ancho base de una portada en la cuadrícula.
const posterBaseWidth = 168.0;

/// Alto de la zona de texto bajo la portada (nombre y dato secundario).
const posterCaptionHeight = 58.0;

/// Portada del muro: la imagen a color, sin marcos ni inclinaciones, con el
/// nombre debajo.
///
/// * En reposo se apaga un poco ([PosterStyle.dim]) para que destaque la
///   enfocada, pero conserva su color.
/// * Al enfocarla (cursor, teclado o mando) sube, la imagen se acerca y se
///   desplaza con el cursor (paralaje) y aparecen cuatro esquinas de spray en
///   el color de acento.
class PosterCard extends ConsumerStatefulWidget {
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

  /// Ancho fijo de la portada (si es nulo se usa [posterBaseWidth]).
  final double? width;

  /// Si es verdadero la portada se apaga un poco hasta que se enfoca.
  final bool dimmed;

  /// Ancho de la portada de [game].
  static double widthFor(Game game) => posterBaseWidth;

  @override
  ConsumerState<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends ConsumerState<PosterCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final width = widget.width ?? posterBaseWidth;
    final lit = _hovered || widget.selected;
    final still = ref.watch(reduceMotionProvider);
    final coverHeight = width * 1.5;

    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: '${game.displayName}, ${game.platform.label}',
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutExpo,
              width: width,
              transform: Matrix4.translationValues(
                0,
                lit && !still ? -6 : 0,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: width,
                    height: coverHeight,
                    child: _cover(lit, still),
                  ),
                  const SizedBox(height: 10),
                  _caption(lit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------- Portada

  Widget _cover(bool lit, bool still) {
    final game = widget.game;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: PosterStyle.card,
            boxShadow: [
              BoxShadow(
                color: PosterStyle.glow,
                blurRadius: lit ? 30 : 10,
                offset: Offset(0, lit ? 18 : 6),
              ),
            ],
          ),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: lit && !still ? 1.07 : 1.0,
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutExpo,
                  child: _art(),
                ),
                // Velo de apagado de las no enfocadas.
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: widget.dimmed && !lit ? 0.4 : 0,
                    duration: const Duration(milliseconds: 280),
                    child: ColoredBox(color: PosterStyle.dim),
                  ),
                ),
                // Sombra baja para que se lean los botones sobre la imagen.
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: lit ? 1 : 0,
                    duration: const Duration(milliseconds: 240),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [PosterStyle.badge, PosterStyle.badgeFade],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(top: 8, left: 8, child: _platformBadge(game)),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: AnimatedOpacity(
                    opacity: lit ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: !lit,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ToolButton(
                            tooltip: 'Editar nombre y portada',
                            icon: Icons.edit_outlined,
                            onPressed: widget.onEdit,
                          ),
                          if (widget.onRemove case final remove?) ...[
                            const SizedBox(width: 28),
                            _ToolButton(
                              tooltip: 'Quitar de la biblioteca',
                              icon: Icons.delete_outline_rounded,
                              hoverFill: PosterStyle.removeHover,
                              onPressed: remove,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: AnimatedOpacity(
            opacity: lit || game.isFavorite ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: _ToolButton(
              tooltip: game.isFavorite
                  ? 'Quitar de favoritos'
                  : 'Marcar favorito',
              icon: Icons.star_rounded,
              customIcon: Icon(
                game.isFavorite
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 24,
                color: game.isFavorite
                    ? PosterStyle.favoriteOn
                    : PosterStyle.favoriteOff,
              ),
              onPressed: widget.onToggleFavorite,
            ),
          ),
        ),
        Positioned.fill(
          left: -7,
          top: -7,
          right: -7,
          bottom: -7,
          child: IgnorePointer(
            child: SprayCorners(active: lit, color: widget.accentColor),
          ),
        ),
      ],
    );
  }

  Widget _platformBadge(Game game) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PosterStyle.badge,
        border: Border(left: BorderSide(color: game.platform.color, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          game.platform.label.toUpperCase(),
          style: TextStyle(
            fontFamily: LakraFonts.label,
            fontWeight: FontWeight.w700,
            fontSize: LakraText.micro,
            letterSpacing: 0.9,
            color: PosterStyle.badgeText,
          ),
        ),
      ),
    );
  }

  Widget _art() {
    final game = widget.game;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            game.platform.color.withValues(alpha: 0.85),
            game.platform.color.withValues(alpha: 0.35),
          ],
        ),
      ),
      child: Center(
        child: StencilText(
          game.displayName.isEmpty ? '?' : game.displayName[0].toUpperCase(),
          size: 96,
          color: PosterStyle.fallbackLetter.withValues(alpha: 0.9),
          shadow: PosterStyle.fallbackShadow.withValues(alpha: 0.4),
        ),
      ),
    );
    final provider = coverProviderFor(game, cacheWidth: 420);
    if (provider == null) return fallback;
    return CoverArt(image: provider, fallback: fallback);
  }

  // ------------------------------------------------------------- Texto

  Widget _caption(bool lit) {
    final game = widget.game;
    final hours = game.playTimeSeconds / 3600;
    final detail = game.playTimeSeconds > 0
        ? '${hours < 10 ? hours.toStringAsFixed(1) : hours.round()} h jugadas'
        : game.tags.isNotEmpty
        ? game.tags.first
        : 'Sin jugar';
    return SizedBox(
      height: posterCaptionHeight - 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontFamily: LakraFonts.marker,
              fontWeight: FontWeight.w700,
              fontSize: 17,
              height: 1.15,
              color: lit
                  ? PosterStyle.title
                  : PosterStyle.title.withValues(alpha: 0.78),
            ),
            child: Text(
              game.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: LakraFonts.label,
              fontWeight: FontWeight.w600,
              fontSize: LakraText.micro,
              letterSpacing: 0.6,
              color: PosterStyle.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón cuadrado pequeño sobre la portada (favorito, editar, quitar).
class _ToolButton extends StatefulWidget {
  const _ToolButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.customIcon,
    this.hoverFill,
  });

  final String tooltip;
  final IconData icon;
  final Widget? customIcon;
  final VoidCallback onPressed;
  final Color? hoverFill;

  @override
  State<_ToolButton> createState() => _ToolButtonState();
}

class _ToolButtonState extends State<_ToolButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverFill = widget.hoverFill ?? PosterStyle.toolForeground;
    final fill = _hovered ? hoverFill : PosterStyle.toolBackground;
    final foreground = _hovered
        ? (widget.hoverFill == null
              ? PosterStyle.toolBackground
              : PosterStyle.toolForeground)
        : PosterStyle.toolForeground;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onPressed,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.customIcon == null
                    ? fill
                    : PosterStyle.toolBackground,
                border: Border.all(
                  color: widget.customIcon != null && _hovered
                      ? PosterStyle.toolForeground
                      : PosterStyle.border,
                ),
              ),
              child:
                  widget.customIcon ??
                  Icon(widget.icon, size: 19, color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
