import 'package:flutter/material.dart';
import 'package:lakra_launcher/app/launch_options.dart';

import 'package:lakra_launcher/features/home/widgets/header/header_brand.dart';
import 'package:lakra_launcher/features/home/widgets/header/header_search.dart';
import 'package:lakra_launcher/features/home/widgets/header/header_tab.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/shared/widgets/grit_button.dart';
import 'package:lakra_launcher/shared/widgets/grunge_title.dart';
import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Etiquetas de las pestañas principales, en el orden de [WallHeader.tab].
const lakraTabLabels = ['Biblioteca', 'Favoritos', 'La tienda de la esquina'];

/// Cabecera al estilo de los menús de *Def Jam*: sin barra, directamente
/// sobre el ladrillo. Título enorme en stencil, pestañas en letra de cartel,
/// búsqueda como placa oscura y botones redondos con borde crema.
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
    final title = lakraTabLabels[tab].toUpperCase();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HeaderStyle.scrim.withValues(alpha: 0.82),
            HeaderStyle.scrim.withValues(alpha: 0.5),
            Colors.transparent,
          ],
          stops: const [0, 0.7, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 960;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 86,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HeaderBrand(),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: GrungeTitle(title),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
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
                      const SizedBox(width: 12),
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
                      const SizedBox(width: 8),
                      if (LaunchOptions.isPortable)
                        GritButton(
                          tooltip: 'Gestor de descargas',
                          icon: Icons.download_for_offline_outlined,
                          onPressed: onDownloads,
                        ),
                      if (LaunchOptions.isPortable) const SizedBox(width: 8),
                      GritButton(
                        tooltip: 'Configuración',
                        icon: Icons.settings_outlined,
                        onPressed: onSettings,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: Row(
                            children: [
                              for (var i = 0; i < lakraTabLabels.length; i++)
                                HeaderTab(
                                  label: lakraTabLabels[i],
                                  selected: i == tab,
                                  onTap: () => onTab(i),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (tab != 2) ...[
                        if (!compact) ...[
                          Text(
                            summary,
                            style: const TextStyle(
                              fontFamily: LakraFonts.label,
                              fontWeight: FontWeight.w800,
                              fontSize: LakraText.caption,
                              color: HeaderStyle.accent,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(width: 12),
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
                          icon: Icons.dashboard_rounded,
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
