import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/theme/components/game_detail_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/shadows.dart';

/// La portada grande de la ficha.
class DetailPoster extends StatelessWidget {
  const DetailPoster({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final cover = coverProviderFor(game, cacheWidth: 560);
    final fallback = Center(
      child: Icon(
        game.platform.icon,
        size: 60,
        color: GameDetailStyle.posterIcon,
      ),
    );
    return SizedBox(
      width: 260,
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: game.platform.color.withValues(alpha: 0.5),
            border: Border.all(color: GameDetailStyle.posterBorder),
            boxShadow: liftedShadow,
          ),
          child: cover == null
              ? fallback
              : CoverArt(image: cover, fallback: fallback),
        ),
      ),
    );
  }
}
