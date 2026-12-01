import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/cover_art.dart';
import 'package:lakra_launcher/shared/animations/drawn_marker.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/accent_colors.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/platform_style.dart';

/// Cartel del carrusel: el enfocado crece y se endereza.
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
        final scale = 1.1 - 0.28 * distance.clamp(0.0, 1.0);
        // Los vecinos se inclinan hacia fuera; el enfocado queda recto.
        final tilt = delta.clamp(-1.5, 1.5) * 0.09;
        return Center(
          child: Transform.rotate(
            angle: tilt,
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: 0.55 + 0.45 * focus,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: BigPictureStyle.posterShadow.withValues(
                              alpha: 0.35 + 0.35 * focus,
                            ),
                            blurRadius: 14 + 30 * focus,
                            offset: Offset(-(4 + 10 * focus), 9 + 22 * focus),
                          ),
                        ],
                      ),
                      child: ClipRect(
                        child: CustomPaint(
                          painter: PaperPainter(
                            seed: game.id,
                            color: BigPictureStyle.posterPaper,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: SizedBox(
                              width: width,
                              height: height,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: BigPictureStyle.posterBorder,
                                    width: 1.4,
                                  ),
                                ),
                                child: _art(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -12,
                      left: width / 2 - 30,
                      child: Tape(
                        angle: Jitter('tape:${game.id}').range(-0.2, 0.2),
                      ),
                    ),
                    if (focus > 0.9)
                      Positioned.fill(
                        left: -12,
                        top: -12,
                        right: -12,
                        bottom: -12,
                        child: IgnorePointer(
                          child: DrawnMarker(
                            color: markerColorFor(accent),
                            seed: 'bp:${game.id}',
                            width: 5,
                          ),
                        ),
                      ),
                  ],
                ),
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
