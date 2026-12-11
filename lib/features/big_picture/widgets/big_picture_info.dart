import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/animations/reveal_in.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Nombre, plataforma, géneros y botón JUGAR del juego enfocado.
class BigPictureInfo extends StatelessWidget {
  const BigPictureInfo({
    super.key,
    required this.game,
    required this.compact,
    required this.onPlay,
  });

  final Game game;
  final bool compact;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.medium,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.15),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Column(
        key: ValueKey(game.id),
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: MaskedReveal(
              child: Text(
                game.displayName.toUpperCase(),
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: LakraFonts.poster,
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 34 : 52,
                  height: 1.05,
                  letterSpacing: 1,
                  color: BigPictureStyle.title,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabelStrip(
                game.platform.label.toUpperCase(),
                color: game.platform.color,
                size: 13,
              ),
              if (game.tags.isNotEmpty)
                Text(
                  game.tags.take(3).join('   '),
                  style: TextStyle(
                    fontFamily: LakraFonts.serif,
                    fontSize: 20,
                    color: BigPictureStyle.tags,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onPlay,
            child: const PlayStamp(
              angle: 0,
              radius: 0,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 6),
              iconSize: 32,
              gap: 6,
              textSize: 30,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }
}
