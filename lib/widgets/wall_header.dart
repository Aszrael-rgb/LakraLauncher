import 'package:flutter/material.dart';

import '../models/launcher_settings.dart';
import '../theme/lakra_colors.dart';
import '../theme/motion.dart';
import 'paper_kit.dart';

/// Etiquetas de las pestañas principales, en el orden de [WallHeader.tab].
const lakraTabLabels = ['Biblioteca', 'Favoritos', 'La tienda de la esquina'];

const _orange = Color(0xFFF28C28);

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
            Colors.black.withValues(alpha: 0.82),
            Colors.black.withValues(alpha: 0.5),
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
                            const _Brand(),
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
                      _search(compact),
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
                                _Tab(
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
                              color: _orange,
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

  Widget _search(bool compact) {
    return AnimatedBuilder(
      animation: searchFocus,
      builder: (context, child) {
        final focused = searchFocus.hasFocus;
        final target = compact
            ? (focused ? 210.0 : 150.0)
            : (focused ? 340.0 : 230.0);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: Motion.medium,
          curve: Curves.easeOutCubic,
          builder: (context, width, _) => SizedBox(
            width: width,
            height: 42,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                border: Border(
                  bottom: BorderSide(
                    color: focused ? _orange : gritCream,
                    width: 3,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
      child: TextField(
        controller: searchController,
        focusNode: searchFocus,
        autofocus: true,
        onChanged: onSearchChanged,
        onSubmitted: onSearchSubmitted,
        cursorColor: _orange,
        style: const TextStyle(
          fontFamily: LakraFonts.poster,
          fontSize: 18,
          letterSpacing: 1.2,
          color: gritCream,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefixIcon: const Icon(Icons.search_rounded, color: gritCream),
          hintText: 'BUSCAR',
          hintStyle: TextStyle(
            fontFamily: LakraFonts.poster,
            fontSize: 18,
            letterSpacing: 1.5,
            color: gritCream.withValues(alpha: 0.5),
          ),
          suffixIcon: compact
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Teclado en pantalla (X)',
                      onPressed: onKeyboard,
                      color: gritCream,
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 19),
                    ),
                    if (hasQuery)
                      IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: onClearSearch,
                        color: gritCream,
                        icon: const Icon(Icons.close_rounded, size: 19),
                      ),
                  ],
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 48),
        ),
      ),
    );
  }
}

/// Marca pequeña en naranja sobre el título, como la firma de un grafiti.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Transform.rotate(
      angle: -0.02,
      child: const StencilText(
        'LAKRA LAUNCHER',
        size: 17,
        color: _orange,
        outline: Color(0xFF0E0C08),
        letterSpacing: 3,
      ),
    ),
  );
}

/// Pestaña en letra de cartel; la activa va en crema con una pincelada naranja.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 22),
      child: LiftOnHover(
        lift: 2,
        scale: 1.05,
        builder: (context, hovered, _) => GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: Motion.fast,
                style: TextStyle(
                  fontFamily: LakraFonts.poster,
                  fontSize: 22,
                  letterSpacing: 1.5,
                  color: selected
                      ? gritCream
                      : (hovered
                            ? Colors.white
                            : gritCream.withValues(alpha: 0.5)),
                  shadows: const [
                    Shadow(
                      color: Colors.black,
                      offset: Offset(-1.5, 2.5),
                      blurRadius: 3,
                    ),
                  ],
                ),
                child: Text(label),
              ),
              const SizedBox(height: 3),
              SizedBox(
                width: 46,
                height: 5,
                child: AnimatedScale(
                  duration: Motion.medium,
                  curve: Curves.easeOutBack,
                  alignment: Alignment.centerLeft,
                  scale: selected ? 1 : 0,
                  child: Transform.rotate(
                    angle: -0.02,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _orange,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
