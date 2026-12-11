import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/updates/update_badge.dart';
import 'package:lakra_launcher/app/launch_options.dart';

import 'package:lakra_launcher/features/home/widgets/header/header_brand.dart';
import 'package:lakra_launcher/features/home/widgets/header/header_search.dart';
import 'package:lakra_launcher/features/home/widgets/header/header_tab.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/shared/widgets/grit_button.dart';
import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Etiquetas de las pestañas principales, en el orden de [WallHeader.tab].
const lakraTabLabels = ['Biblioteca', 'Favoritos', 'La tienda de la esquina'];

/// Cabecera: sin barra, directamente sobre la pared. Las pestañas son el
/// título (letra enorme en contorno que se rellena y se subraya con spray),
/// y a la derecha van la búsqueda, las acciones y los filtros.
class WallHeader extends StatelessWidget {
  const WallHeader({
    super.key,
    required this.accent,
    required this.tab,
    required this.onTab,
    required this.searchController,
    required this.searchFocus,
    required this.hasQuery,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onKeyboard,
    required this.onClearSearch,
    required this.onRefresh,
    required this.onAdd,
    required this.onBigPicture,
    required this.onSettings,
    required this.onDownloads,
    required this.genreLabel,
    required this.onGenre,
    required this.viewMode,
    required this.onViewMode,
    required this.summary,
  });

  final Color accent;
  final int tab;
  final ValueChanged<int> onTab;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final bool hasQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onKeyboard;
  final VoidCallback onClearSearch;
  final VoidCallback onRefresh;
  final VoidCallback onAdd;
  final VoidCallback onBigPicture;
  final VoidCallback onSettings;
  final VoidCallback onDownloads;
  final String genreLabel;
  final VoidCallback onGenre;
  final GameViewMode viewMode;
  final ValueChanged<GameViewMode> onViewMode;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HeaderStyle.scrim.withValues(alpha: 0.8),
            HeaderStyle.scrim.withValues(alpha: 0.35),
            Colors.transparent,
          ],
          stops: const [0, 0.75, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 1100;
            final tabSize = constraints.maxWidth >= 1250
                ? 38.0
                : compact
                ? 26.0
                : 32.0;
            final tabs = SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (var i = 0; i < lakraTabLabels.length; i++)
                    HeaderTab(
                      label: lakraTabLabels[i],
                      selected: i == tab,
                      fontSize: tabSize,
                      onTap: () => onTab(i),
                    ),
                ],
              ),
            );
            final actions = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HeaderSearch(
                  compact: compact,
                  controller: searchController,
                  focusNode: searchFocus,
                  hasQuery: hasQuery,
                  onChanged: onSearchChanged,
                  onSubmitted: onSearchSubmitted,
                  onKeyboard: onKeyboard,
                  onClear: onClearSearch,
                ),
                const SizedBox(width: 14),
                GritButton(
                  tooltip: 'Actualizar biblioteca',
                  icon: Icons.refresh_rounded,
                  onPressed: onRefresh,
                ),
                const SizedBox(width: 8),
                GritButton(
                  tooltip: 'Añadir juego',
                  icon: Icons.add_rounded,
                  onPressed: onAdd,
                ),
                const SizedBox(width: 8),
                GritButton(
                  tooltip: 'Modo Big Picture (Start + Back, 1 s)',
                  icon: Icons.tv_rounded,
                  onPressed: onBigPicture,
                ),
                if (LaunchOptions.isPortable) ...[
                  const SizedBox(width: 8),
                  UpdateBadge(
                    child: GritButton(
                      tooltip: 'Actualizaciones',
                      icon: Icons.system_update_alt_rounded,
                      onPressed: onDownloads,
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                GritButton(
                  tooltip: 'Configuración',
                  icon: Icons.settings_outlined,
                  onPressed: onSettings,
                ),
              ],
            );
            if (compact) {
              // Ventanas estrechas: marca y acciones arriba, pestañas y
              // filtros debajo, para que nada se pise.
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: HeaderBrand(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      actions,
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: tabs),
                      if (tab != 2) ...[
                        GritButton(
                          tooltip: genreLabel,
                          icon: Icons.sell_outlined,
                          onPressed: onGenre,
                          size: 34,
                        ),
                        const SizedBox(width: 6),
                        GritButton(
                          tooltip: 'Vista de cuadrícula',
                          icon: Icons.grid_view_rounded,
                          selected: viewMode == GameViewMode.grid,
                          onPressed: () => onViewMode(GameViewMode.grid),
                          size: 34,
                        ),
                        const SizedBox(width: 6),
                        GritButton(
                          tooltip: 'Vista de lista',
                          icon: Icons.view_list_rounded,
                          selected: viewMode == GameViewMode.list,
                          onPressed: () => onViewMode(GameViewMode.list),
                          size: 34,
                        ),
                      ],
                    ],
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HeaderBrand(),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          children: [
                            for (var i = 0; i < lakraTabLabels.length; i++)
                              HeaderTab(
                                label: lakraTabLabels[i],
                                selected: i == tab,
                                fontSize: tabSize,
                                onTap: () => onTab(i),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HeaderSearch(
                          compact: compact,
                          controller: searchController,
                          focusNode: searchFocus,
                          hasQuery: hasQuery,
                          onChanged: onSearchChanged,
                          onSubmitted: onSearchSubmitted,
                          onKeyboard: onKeyboard,
                          onClear: onClearSearch,
                        ),
                        const SizedBox(width: 14),
                        GritButton(
                          tooltip: 'Actualizar biblioteca',
                          icon: Icons.refresh_rounded,
                          onPressed: onRefresh,
                        ),
                        const SizedBox(width: 8),
                        GritButton(
                          tooltip: 'Añadir juego',
                          icon: Icons.add_rounded,
                          onPressed: onAdd,
                        ),
                        const SizedBox(width: 8),
                        GritButton(
                          tooltip: 'Modo Big Picture (Start + Back, 1 s)',
                          icon: Icons.tv_rounded,
                          onPressed: onBigPicture,
                        ),
                        if (LaunchOptions.isPortable) ...[
                          const SizedBox(width: 8),
                          UpdateBadge(
                            child: GritButton(
                              tooltip: 'Actualizaciones',
                              icon: Icons.system_update_alt_rounded,
                              onPressed: onDownloads,
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        GritButton(
                          tooltip: 'Configuración',
                          icon: Icons.settings_outlined,
                          onPressed: onSettings,
                        ),
                      ],
                    ),
                    if (tab != 2) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!compact) ...[
                            Text(
                              summary,
                              style: TextStyle(
                                fontFamily: LakraFonts.label,
                                fontWeight: FontWeight.w700,
                                fontSize: LakraText.caption,
                                color: HeaderStyle.muted,
                                letterSpacing: 1.6,
                              ),
                            ),
                            const SizedBox(width: 14),
                          ],
                          if (compact)
                            GritButton(
                              tooltip: genreLabel,
                              icon: Icons.sell_outlined,
                              onPressed: onGenre,
                              size: 34,
                            )
                          else
                            GritButton(
                              tooltip: 'Filtrar por género',
                              label: genreLabel.toUpperCase(),
                              onPressed: onGenre,
                              size: 34,
                            ),
                          const SizedBox(width: 8),
                          GritButton(
                            tooltip: 'Vista de cuadrícula',
                            icon: Icons.grid_view_rounded,
                            selected: viewMode == GameViewMode.grid,
                            onPressed: () => onViewMode(GameViewMode.grid),
                            size: 34,
                          ),
                          const SizedBox(width: 6),
                          GritButton(
                            tooltip: 'Vista de lista',
                            icon: Icons.view_list_rounded,
                            selected: viewMode == GameViewMode.list,
                            onPressed: () => onViewMode(GameViewMode.list),
                            size: 34,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
