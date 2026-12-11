import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/shared/animations/spray_corners.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';

/// Portada del carrusel: la enfocada crece y se ilumina; las vecinas se
/// apagan. Sin marcos ni inclinaciones.
class BigPoster extends StatelessWidget {
  const BigPoster({
    super.key,
    required this.game,
    required this.page,
    required this.controller,
    required this.accent,
    required this.width,
    required this.height,
  });

  final Game game;
  final int page;
  final PageController controller;
  final Color accent;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final current =
            controller.hasClients && controller.position.haveDimensions
            ? controller.page ?? controller.initialPage.toDouble()
            : controller.initialPage.toDouble();
        final delta = page - current;
        final distance = delta.abs().clamp(0.0, 2.0);
        final focus = (1 - distance).clamp(0.0, 1.0);
        final scale = 1.08 - 0.26 * distance.clamp(0.0, 1.0);
        return Center(
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: 0.45 + 0.55 * focus,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: BigPictureStyle.posterPaper,
                      boxShadow: [
                        BoxShadow(
                          color: BigPictureStyle.posterShadow.withValues(
                            alpha: 0.35 + 0.35 * focus,
                          ),
                          blurRadius: 16 + 34 * focus,
                          offset: Offset(0, 10 + 22 * focus),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: ClipRect(child: _art()),
                    ),
                  ),
                  Positioned.fill(
                    left: -10,
                    top: -10,
                    right: -10,
                    bottom: -10,
                    child: IgnorePointer(
                      child: SprayCorners(active: focus > 0.9, color: accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _art() {
    final fallback = ColoredBox(
      color: game.platform.color.withValues(alpha: 0.7),
      child: Center(
        child: Icon(
          game.platform.icon,
          size: 56,
          color: BigPictureStyle.fallbackIcon,
        ),
      ),
    );
    final provider = coverProviderFor(game, cacheWidth: 560);
    if (provider == null) return fallback;
    return CoverArt(image: provider, fallback: fallback);
  }
}
