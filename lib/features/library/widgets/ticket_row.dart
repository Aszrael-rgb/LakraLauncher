import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/theme/components/ticket_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Fila de la vista de lista: miniatura, nombre en serif y plataforma. La
/// fila enfocada se ilumina y una barra de color crece a su izquierda.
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
    return RepaintBoundary(
      child: Semantics(
        button: true,
        selected: selected,
        label: '${game.displayName}, ${game.platform.label}',
        child: LiftOnHover(
          lift: 0,
          scale: 1.0,
          builder: (context, hovered, _) {
            final lit = hovered || selected;
            return GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: Motion.medium,
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: lit ? TicketStyle.paperLit : TicketStyle.paper,
                  border: Border(
                    bottom: BorderSide(color: TicketStyle.line),
                    left: BorderSide(
                      color: lit ? accentColor : game.platform.color,
                      width: lit ? 6 : 3,
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                child: Row(
                  children: [
                    SizedBox(width: 38, height: 54, child: _thumb()),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: LakraFonts.marker,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                              height: 1.1,
                              color: TicketStyle.title,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            game.tags.isEmpty
                                ? game.platform.label
                                : '${game.platform.label}   ${game.tags.take(3).join(', ')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: LakraFonts.label,
                              fontWeight: FontWeight.w600,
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
                        size: 24,
                        color: game.isFavorite
                            ? TicketStyle.favoriteOn
                            : TicketStyle.favoriteOff,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Editar nombre y portada',
                      onPressed: onEdit,
                      color: TicketStyle.subtitle,
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                    if (onRemove case final remove?) ...[
                      const SizedBox(width: 16),
                      IconButton(
                        tooltip: 'Quitar de la biblioteca',
                        onPressed: remove,
                        color: TicketStyle.subtitle,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                        ),
                      ),
                    ],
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
    final provider = coverProviderFor(game, cacheWidth: 96);
    if (provider == null) return fallback;
    return CoverArt(image: provider, fallback: fallback);
  }
}
