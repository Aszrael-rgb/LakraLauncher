import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/platform_style.dart';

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
            child: StencilText(
              game.displayName.toUpperCase(),
              size: compact ? 28 : 44,
              maxLines: compact ? 1 : 2,
              align: TextAlign.center,
              color: BigPictureStyle.title,
              outline: BigPictureStyle.titleOutline,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabelStrip(
                game.platform.label.toUpperCase(),
                color: game.platform.color,
                size: 13,
              ),
              if (game.tags.isNotEmpty)
                MarkerText(
                  game.tags.take(3).join(' · '),
                  size: 18,
                  color: BigPictureStyle.tags,
                ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onPlay,
            child: const PlayStamp(
              angle: -0.03,
              radius: 6,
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
