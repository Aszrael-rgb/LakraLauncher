import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/animations/drawn_marker.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/theme/accent_colors.dart';
import 'package:lakra_launcher/theme/components/ticket_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/shadows.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Fila de la vista de lista: un boleto de papel con el nombre a mano.
class TicketRow extends StatelessWidget {
  const TicketRow({
    super.key,
    required this.game,
    required this.accentColor,
    required this.onTap,
    required this.onEdit,
    required this.onToggleFavorite,
    this.selected = false,
    this.onRemove,
  });

  final Game game;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final tilt = Jitter('row:${game.id}').range(-0.006, 0.006);
    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: selected,
        label: '${game.displayName}, ${game.platform.label}',
        child: LiftOnHover(
          lift: 3,
          scale: 1.015,
          builder: (context, hovered, _) {
            final lit = hovered || selected;
            return GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: Motion.medium,
                curve: Curves.easeOutBack,
                transformAlignment: Alignment.center,
                transform: Matrix4.rotationZ(lit ? 0 : tilt),
                decoration: BoxDecoration(
                  boxShadow: lit ? liftedShadow : paperShadow,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: CustomPaint(
                        painter: PaperPainter(
                          seed: 'ticket:${game.id}',
                          color: lit ? TicketStyle.paperLit : TicketStyle.paper,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: selected
                                    ? accentColor
                                    : game.platform.color,
                                width: 8,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: TicketStyle.thumbBorder,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: _thumb(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    MarkerText(
                                      game.displayName,
                                      size: 18,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      game.tags.isEmpty
                                          ? game.platform.label
                                          : '${game.platform.label} · ${game.tags.take(3).join(', ')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: LakraFonts.label,
                                        fontSize: LakraText.caption,
                                        color: TicketStyle.subtitle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: game.isFavorite
                                    ? 'Quitar de favoritos'
                                    : 'Marcar favorito',
                                onPressed: onToggleFavorite,
                                icon: Icon(
                                  game.isFavorite
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: game.isFavorite
                                      ? TicketStyle.favoriteOn
                                      : TicketStyle.favoriteOff,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Editar nombre y portada',
                                onPressed: onEdit,
                                icon: const Icon(Icons.edit_outlined, size: 18),
                              ),
                              if (onRemove case final remove?)
                                IconButton(
                                  tooltip: 'Quitar de la biblioteca',
                                  onPressed: remove,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (lit)
                      Positioned.fill(
                        left: -6,
                        top: -6,
                        right: -6,
                        bottom: -6,
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: DrawnMarker(
                              color: markerColorFor(accentColor),
                              seed: 'row-sel:${game.id}',
                              width: 3.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _thumb() {
    final fallback = ColoredBox(
      color: game.platform.color.withValues(alpha: 0.7),
      child: Icon(game.platform.icon, size: 16, color: TicketStyle.thumbIcon),
    );
    if (game.coverPath != null) {
      return Image.file(
        File(game.coverPath!),
        fit: BoxFit.cover,
        cacheWidth: 96,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (game.automaticCoverUrl != null) {
      return Image.network(
        game.automaticCoverUrl!,
        fit: BoxFit.cover,
        cacheWidth: 96,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return fallback;
  }
}
