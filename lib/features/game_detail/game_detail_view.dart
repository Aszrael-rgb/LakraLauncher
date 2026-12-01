import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/game_detail/widgets/detail_poster.dart';
import 'package:lakra_launcher/features/game_detail/widgets/detail_sheet.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/theme/components/game_detail_style.dart';

/// Ficha del juego: el cartel se despega de la pared y queda en primer plano,
/// con la información escrita en una hoja de papel a su lado.
class GameDetailView extends StatelessWidget {
  const GameDetailView({
    super.key,
    required this.game,
    required this.accentColor,
    required this.onBack,
    required this.onPlay,
    this.scrollController,
    this.onRefreshMetadata,
    this.metadataBusy = false,
  });

  final Game game;
  final Color accentColor;
  final VoidCallback onBack;
  final VoidCallback onPlay;
  final ScrollController? scrollController;
  final VoidCallback? onRefreshMetadata;
  final bool metadataBusy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 30),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 640;
            final poster = DetailPoster(game: game);
            final sheet = DetailSheet(
              game: game,
              onPlay: onPlay,
              onRefreshMetadata: onRefreshMetadata,
              metadataBusy: metadataBusy,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StickerButton(
                      tooltip: 'Volver al muro',
                      label: '← VOLVER',
                      onPressed: onBack,
                      fill: GameDetailStyle.backButton,
                      angle: -0.03,
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                if (narrow) ...[
                  Center(child: poster),
                  const SizedBox(height: 28),
                  sheet,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      poster,
                      const SizedBox(width: 36),
                      Expanded(child: sheet),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
