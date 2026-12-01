import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/store/data/catalog_item.dart';
import 'package:lakra_launcher/shared/animations/drawn_marker.dart';
import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/painters/paper_painter.dart';
import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/accent_colors.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/shadows.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Ficha de un juego del catálogo, colgada con cinta.
class CatalogCard extends StatelessWidget {
  const CatalogCard({
    super.key,
    required this.item,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final CatalogItem item;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tilt = Jitter('store:${item.id}').range(-0.03, 0.03);
    return LiftOnHover(
      lift: 8,
      builder: (context, hovered, _) {
        final lit = hovered || selected;
        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Curves.easeOutBack,
            transformAlignment: Alignment.center,
            transform: Matrix4.rotationZ(lit ? 0 : tilt),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: lit ? liftedShadow : paperShadow,
                    ),
                    child: ClipRect(
                      child: CustomPaint(
                        painter: PaperPainter(
                          seed: 'tag:${item.id}',
                          color: StoreStyle.cardPaper,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: StoreStyle.cardBorder,
                                      width: 1.4,
                                    ),
                                    color: StoreStyle.cardImageBackground,
                                  ),
                                  child: SizedBox.expand(
                                    child: item.coverUrl == null
                                        ? const Icon(
                                            Icons.sports_esports_outlined,
                                            size: 36,
                                          )
                                        : Image.network(
                                            item.coverUrl.toString(),
                                            fit: BoxFit.cover,
                                            cacheWidth: 460,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.broken_image_outlined,
                                                ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              MarkerText(item.title, size: 16, maxLines: 1),
                              if (item.subtitle != null) ...[
                                const SizedBox(height: 3),
                                LabelStrip(
                                  item.subtitle!.toUpperCase(),
                                  color: StoreStyle.cardTag,
                                  size: LakraText.micro,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  left: 22,
                  child: IgnorePointer(child: Tape(angle: tilt * 4)),
                ),
                if (lit)
                  Positioned.fill(
                    left: -9,
                    top: -9,
                    right: -9,
                    bottom: -9,
                    child: IgnorePointer(
                      child: DrawnMarker(
                        color: markerColorFor(accent),
                        seed: 'store-sel:${item.id}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
