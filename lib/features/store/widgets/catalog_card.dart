import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/store/data/catalog_item.dart';
import 'package:lakra_launcher/shared/animations/spray_corners.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Ficha de un juego del catálogo: portada a color y nombre debajo. Al
/// enfocarla sube, la imagen se acerca y aparecen las esquinas de spray.
class CatalogCard extends StatefulWidget {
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
  State<CatalogCard> createState() => _CatalogCardState();
}

class _CatalogCardState extends State<CatalogCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final lit = _hovered || widget.selected;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutExpo,
          transform: Matrix4.translationValues(0, lit ? -6 : 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: StoreStyle.cardImageBackground,
                      ),
                      child: ClipRect(
                        child: AnimatedScale(
                          scale: lit ? 1.07 : 1,
                          duration: const Duration(milliseconds: 520),
                          curve: Curves.easeOutExpo,
                          child: item.coverUrl == null
                              ? Icon(
                                  Icons.sports_esports_outlined,
                                  size: 36,
                                  color: StoreStyle.searchHint,
                                )
                              : Image.network(
                                  item.coverUrl.toString(),
                                  fit: BoxFit.cover,
                                  cacheWidth: 460,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.broken_image_outlined,
                                    color: StoreStyle.searchHint,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      left: -7,
                      top: -7,
                      right: -7,
                      bottom: -7,
                      child: IgnorePointer(
                        child: SprayCorners(active: lit, color: widget.accent),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: LakraFonts.marker,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: StoreStyle.cardTitle,
                ),
              ),
              if (item.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  item.subtitle!.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: LakraFonts.label,
                    fontWeight: FontWeight.w600,
                    fontSize: LakraText.micro,
                    letterSpacing: 0.8,
                    color: StoreStyle.cardTag,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
