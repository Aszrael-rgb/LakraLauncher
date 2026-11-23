import 'package:flutter/material.dart';

import '../models/game.dart';
import '../theme/lakra_colors.dart';
import 'cover_art.dart';
import 'paper_kit.dart';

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

  String get _playTime {
    final hours = game.playTimeSeconds ~/ 3600;
    final minutes = (game.playTimeSeconds % 3600) ~/ 60;
    if (hours == 0) return '$minutes min';
    return '$hours h ${minutes.toString().padLeft(2, '0')} min';
  }

  ImageProvider<Object>? get _cover => coverProviderFor(game, cacheWidth: 560);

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
            final poster = _poster();
            final sheet = _sheet(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StickerButton(
                      tooltip: 'Volver al muro',
                      label: '← VOLVER',
                      onPressed: onBack,
                      fill: Colors.white,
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

  Widget _poster() {
    final cover = _cover;
    return SizedBox(
      width: 230,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: -0.03,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 18,
                    offset: Offset(6, 10),
                  ),
                ],
              ),
              child: ClipRect(
                child: CustomPaint(
                  painter: const PaperPainter(
                    seed: 'detail',
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: game.platform.color.withValues(alpha: 0.5),
                          border: Border.all(
                            color: LakraColors.ink,
                            width: 1.4,
                          ),
                        ),
                        child: cover == null
                            ? Center(
                                child: Icon(
                                  game.platform.icon,
                                  size: 60,
                                  color: Colors.white,
                                ),
                              )
                            : CoverArt(
                                image: cover,
                                fallback: Center(
                                  child: Icon(
                                    game.platform.icon,
                                    size: 60,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(top: -12, left: 70, child: Tape(width: 84)),
          const Positioned(
            bottom: -8,
            right: -14,
            child: Tape(width: 70, angle: 0.6),
          ),
        ],
      ),
    );
  }

  Widget _sheet(BuildContext context) {
    return PaperSheet(
      seed: 'detail-sheet:${game.id}',
      angle: 0.008,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StencilText(
            game.displayName.toUpperCase(),
            size: 42,
            maxLines: 3,
            color: LakraColors.ink,
            shadow: LakraColors.yellow,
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
                fill: LakraColors.yellow,
                angle: 0.03,
                radius: 4,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, size: 17),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'TIEMPO JUGADO · $_playTime',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: LakraFonts.label,
                          fontWeight: FontWeight.w800,
                          fontSize: LakraText.caption,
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
            const _Heading('GÉNEROS'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, tag) in game.tags.indexed)
                  LabelStrip(
                    tag,
                    color: i.isEven ? LakraColors.blue : LakraColors.red,
                    angle: (i.isEven ? -1 : 1) * 0.025,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          const _Heading('SOBRE ESTE JUEGO'),
          const SizedBox(height: 8),
          MarkerText(
            game.description.isEmpty
                ? 'Todavía no hay descripción guardada. Puedes buscar el nombre y la carátula oficial del juego en Steam Store.'
                : game.description,
            size: 19,
            height: 1.3,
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
                  fill: const Color(0xFF6FA8DC),
                ),
              ],
            ),
          ],
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: _PlayStamp(onPressed: onPlay),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 22, height: 4, color: LakraColors.red),
      const SizedBox(width: 8),
      Text(
        text,
        style: const TextStyle(
          fontFamily: LakraFonts.poster,
          fontSize: 17,
          letterSpacing: 1.5,
          color: LakraColors.ink,
        ),
      ),
    ],
  );
}

/// El botón JUGAR es un sello rojo enorme.
class _PlayStamp extends StatelessWidget {
  const _PlayStamp({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LiftOnHover(
      lift: 6,
      scale: 1.07,
      builder: (context, hovered, _) => GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          label: 'Jugar',
          child: Sticker(
            fill: LakraColors.red,
            angle: hovered ? 0 : -0.04,
            radius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow_rounded, size: 34, color: Colors.white),
                SizedBox(width: 8),
                StencilText(
                  'JUGAR',
                  size: 34,
                  color: Colors.white,
                  letterSpacing: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
