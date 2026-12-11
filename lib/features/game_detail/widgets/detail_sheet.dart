import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/game_detail/widgets/detail_heading.dart';
import 'package:lakra_launcher/features/game_detail/widgets/detail_play_button.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/theme/components/game_detail_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Hoja con el nombre, los datos y la descripción del juego.
class DetailSheet extends StatelessWidget {
  const DetailSheet({
    super.key,
    required this.game,
    required this.onPlay,
    this.onRefreshMetadata,
    this.metadataBusy = false,
  });

  final Game game;
  final VoidCallback onPlay;
  final VoidCallback? onRefreshMetadata;
  final bool metadataBusy;

  String get _playTime {
    final hours = game.playTimeSeconds ~/ 3600;
    final minutes = (game.playTimeSeconds % 3600) ~/ 60;
    if (hours == 0) return '$minutes min';
    return '$hours h ${minutes.toString().padLeft(2, '0')} min';
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GameDetailStyle.panel,
        border: Border.all(color: GameDetailStyle.panelBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StencilText(
              game.displayName.toUpperCase(),
              size: 52,
              maxLines: 3,
              color: GameDetailStyle.title,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LabelStrip(
                  game.platform.label.toUpperCase(),
                  color: game.platform.color,
                  size: LakraText.caption,
                  angle: -0.02,
                ),
                Sticker(
                  fill: GameDetailStyle.playTimeSticker,
                  angle: 0.03,
                  radius: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 17,
                        color: GameDetailStyle.playTimeForeground,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'TIEMPO JUGADO: $_playTime',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: LakraFonts.label,
                            fontWeight: FontWeight.w800,
                            fontSize: LakraText.caption,
                            color: GameDetailStyle.playTimeForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (game.tags.isNotEmpty) ...[
              const SizedBox(height: 20),
              const DetailHeading('GÉNEROS'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, tag) in game.tags.indexed)
                    LabelStrip(
                      tag,
                      color: i.isEven
                          ? GameDetailStyle.tagEven
                          : GameDetailStyle.tagOdd,
                      angle: (i.isEven ? -1 : 1) * 0.025,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            const DetailHeading('SOBRE ESTE JUEGO'),
            const SizedBox(height: 8),
            MarkerText(
              game.description.isEmpty
                  ? 'Todavía no hay descripción guardada. Puedes buscar el nombre y la carátula oficial del juego en Steam Store.'
                  : game.description,
              size: 19,
              height: 1.4,
              color: GameDetailStyle.body,
            ),
            if (onRefreshMetadata != null) ...[
              const SizedBox(height: 14),
              Wrap(
                children: [
                  StickerButton(
                    tooltip: 'Actualizar datos desde Steam',
                    label: metadataBusy
                        ? 'BUSCANDO EN STEAM…'
                        : 'ACTUALIZAR DE STEAM',
                    onPressed: metadataBusy ? null : onRefreshMetadata,
                    fill: GameDetailStyle.refreshButton,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 28),
            Align(
              alignment: Alignment.centerLeft,
              child: DetailPlayButton(onPressed: onPlay),
            ),
          ],
        ),
      ),
    );
  }
}
