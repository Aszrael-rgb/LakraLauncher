import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/components/game_detail_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/shadows.dart';

/// El cartel grande de la ficha, pegado con dos tiras de cinta.
class DetailPoster extends StatelessWidget {
  const DetailPoster({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final cover = coverProviderFor(game, cacheWidth: 560);
    return SizedBox(
      width: 230,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: -0.03,
            child: DecoratedBox(
              decoration: const BoxDecoration(boxShadow: liftedShadow),
              child: ClipRect(
                child: CustomPaint(
                  painter: const PaperPainter(
                    seed: 'detail',
                    color: GameDetailStyle.posterPaper,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: game.platform.color.withValues(alpha: 0.5),
                          border: Border.all(
                            color: GameDetailStyle.posterBorder,
                            width: 1.4,
                          ),
                        ),
                        child: cover == null
                            ? Center(
                                child: Icon(
                                  game.platform.icon,
                                  size: 60,
                                  color: GameDetailStyle.posterIcon,
                                ),
                              )
                            : CoverArt(
                                image: cover,
                                fallback: Center(
                                  child: Icon(
                                    game.platform.icon,
                                    size: 60,
                                    color: GameDetailStyle.posterIcon,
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
}
