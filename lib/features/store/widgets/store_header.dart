import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/store/catalog_choice.dart';
import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';

/// Rótulo de la tienda, botones de catálogo y búsqueda.
class StoreHeader extends StatelessWidget {
  const StoreHeader({
    super.key,
    required this.selected,
    required this.hasFeed,
    required this.onSelect,
    required this.searchField,
    this.onBack,
  });

  final CatalogChoice selected;

  /// Si ya hay una URL de feed configurada.
  final bool hasFeed;
  final ValueChanged<CatalogChoice> onSelect;
  final Widget searchField;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                StickerButton(
                  tooltip: 'Volver',
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                  fill: StoreStyle.backButton,
                  angle: -0.08,
                ),
                const SizedBox(width: 14),
              ],
              Flexible(
                child: Transform.rotate(
                  angle: -0.015,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    decoration: BoxDecoration(
                      color: StoreStyle.signBackground,
                      border: Border.all(
                        color: StoreStyle.signBorder,
                        width: 3,
                      ),
                      boxShadow: StoreStyle.signShadows,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: const StencilText(
                        'La tienda de la esquina',
                        size: 34,
                        color: StoreStyle.signText,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const MarkerText(
            'Catálogo público · solo fichas y portadas',
            size: 17,
            color: StoreStyle.tagline,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final choice in CatalogChoice.values) _button(choice),
              searchField,
            ],
          ),
        ],
      ),
    );
  }

  Widget _button(CatalogChoice choice) {
    // El botón del feed lleva puntos suspensivos mientras no tenga URL.
    final label = choice == CatalogChoice.feed && !hasFeed
        ? '${choice.label}…'
        : choice.label;
    return StickerButton(
      tooltip: choice.tooltip,
      label: label,
      fill: choice == selected
          ? StoreStyle.sourceButtonSelected
          : StoreStyle.sourceButton,
      angle: choice.angle,
      onPressed: () => onSelect(choice),
    );
  }
}
