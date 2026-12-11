import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/store/catalog_choice.dart';
import 'package:lakra_launcher/shared/widgets/grit_button.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Título de la tienda, botones de catálogo y búsqueda.
class StoreHeader extends StatelessWidget {
  const StoreHeader({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.searchField,
    this.onBack,
  });

  final CatalogChoice selected;

  final ValueChanged<CatalogChoice> onSelect;
  final Widget searchField;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 14, 32, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                GritButton(
                  tooltip: 'Volver',
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                ),
                const SizedBox(width: 18),
              ],
              Flexible(
                child: Text(
                  'Catálogo público · solo fichas y portadas',
                  style: TextStyle(
                    fontFamily: LakraFonts.serif,
                    fontSize: 19,
                    color: StoreStyle.tagline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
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
    return GritButton(
      tooltip: choice.tooltip,
      label: choice.label.toUpperCase(),
      selected: choice == selected,
      size: 38,
      onPressed: () => onSelect(choice),
    );
  }
}
