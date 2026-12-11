import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/actions/library_actions.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/navigation/library_selection.dart';
import 'package:lakra_launcher/features/library/navigation/wall_geometry.dart';
import 'package:lakra_launcher/features/library/widgets/poster_card.dart';
import 'package:lakra_launcher/features/library/widgets/spotlight/spotlight_panel.dart';
import 'package:lakra_launcher/shared/animations/reveal_in.dart';
import 'package:lakra_launcher/shared/widgets/selection_builder.dart';

/// Cuadrícula de portadas a la izquierda y, si hay espacio, el panel con el
/// juego enfocado a la derecha (como un menú de consola).
class PosterWall extends StatelessWidget {
  const PosterWall({
    super.key,
    required this.games,
    required this.accent,
    required this.selection,
    required this.actions,
    required this.onLaunch,
    required this.onOpenDetails,
  });

  static const topPadding = 6.0;
  static const rowGap = 30.0;

  final List<Game> games;
  final Color accent;
  final LibrarySelection selection;
  final LibraryActions actions;
  final ValueChanged<Game> onLaunch;
  final ValueChanged<Game> onOpenDetails;

  int _clamped(int index) => index.clamp(0, games.length - 1).toInt();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 860;
        final doorWidth = wide
            ? (constraints.maxWidth * 0.38).clamp(340.0, 520.0)
            : 0.0;
        final boardWidth = constraints.maxWidth - doorWidth;
        const gap = 26.0;
        final columns = boardWidth >= 820 ? 4 : 3;
        final cellWidth = (boardWidth - 72 - gap * (columns - 1)) / columns;
        final cardWidth = cellWidth.clamp(110.0, 200.0).toDouble();
        // Altura de una celda: portada 2:3 y la zona de texto.
        final cellHeight = cardWidth * 1.5 + posterCaptionHeight;
        selection.wall = WallGeometry(
          columns: columns,
          cardWidth: cardWidth,
          cellHeight: cellHeight,
          strideX: cellWidth + gap,
          strideY: cellHeight + rowGap,
        );
        // Rejilla perezosa: solo se construyen (y decodifican portadas de)
        // los carteles visibles, aunque la biblioteca tenga cientos.
        final board = CustomScrollView(
          controller: selection.wallScroll,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(36, topPadding + 8, 36, 30),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: rowGap,
                  mainAxisExtent: cellHeight,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final row = index ~/ columns;
                  final card = SelectionBuilder(
                    selection: selection.index,
                    selects: (value) => _clamped(value) == index,
                    builder: (context, selected) => _poster(
                      games[index],
                      index: index,
                      width: cardWidth,
                      selected: selected,
                    ),
                  );
                  // La entrada escalonada solo en las primeras filas: en las
                  // demás se repetiría al hacer scroll.
                  return Align(
                    alignment: Alignment.topLeft,
                    child: row < 4
                        ? RevealIn(
                            index: index % columns + row * 2,
                            child: card,
                          )
                        : card,
                  );
                }, childCount: games.length),
              ),
            ),
          ],
        );
        if (!wide) return board;
        return Row(
          children: [
            Expanded(child: board),
            SizedBox(width: doorWidth, child: _door()),
          ],
        );
      },
    );
  }

  Widget _door() {
    return ValueListenableBuilder<int>(
      valueListenable: selection.index,
      builder: (context, index, _) {
        final focused = games[_clamped(index)];
        return SpotlightPanel(
          game: focused,
          accent: accent,
          onPlay: () => onLaunch(focused),
          onDetails: () => onOpenDetails(focused),
          onToggleFavorite: () => unawaited(actions.toggleFavorite(focused)),
        );
      },
    );
  }

  Widget _poster(
    Game game, {
    required int index,
    required double width,
    required bool selected,
  }) {
    return MouseRegion(
      onEnter: (_) => selection.index.value = index,
      child: PosterCard(
        game: game,
        accentColor: accent,
        selected: selected,
        width: width,
        dimmed: true,
        onTap: () => onOpenDetails(game),
        onEdit: () => unawaited(actions.edit(game)),
        onToggleFavorite: () => unawaited(actions.toggleFavorite(game)),
        onRemove: game.isManual
            ? () => unawaited(actions.removeManualGame(game))
            : null,
      ),
    );
  }
}
