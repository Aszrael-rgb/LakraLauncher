import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/actions/library_actions.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/navigation/library_selection.dart';
import 'package:lakra_launcher/features/library/widgets/ticket_row.dart';
import 'package:lakra_launcher/shared/animations/paste_in.dart';
import 'package:lakra_launcher/shared/widgets/selection_builder.dart';

/// Vista de lista: una fila de boleto por juego.
class GameList extends StatelessWidget {
  const GameList({
    super.key,
    required this.games,
    required this.accent,
    required this.selection,
    required this.actions,
    required this.onLaunch,
  });

  static const topPadding = 20.0;
  static const rowHeight = 66.0;
  static const rowGap = 10.0;
  static const rowStride = rowHeight + rowGap;

  final List<Game> games;
  final Color accent;
  final LibrarySelection selection;
  final LibraryActions actions;
  final ValueChanged<Game> onLaunch;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: selection.listScroll,
      padding: const EdgeInsets.fromLTRB(30, topPadding, 30, 20),
      itemCount: games.length,
      separatorBuilder: (_, _) => const SizedBox(height: rowGap),
      itemBuilder: (context, index) => PasteIn(
        index: index,
        startAngle: 0.02,
        child: SizedBox(
          height: rowHeight,
          child: SelectionBuilder(
            selection: selection.index,
            selects: (value) => value == index,
            builder: (context, selected) => _row(games[index], selected),
          ),
        ),
      ),
    );
  }

  Widget _row(Game game, bool selected) {
    return TicketRow(
      game: game,
      accentColor: accent,
      selected: selected,
      onTap: () => onLaunch(game),
      onEdit: () => unawaited(actions.edit(game)),
      onToggleFavorite: () => unawaited(actions.toggleFavorite(game)),
      onRemove: game.isManual
          ? () => unawaited(actions.removeManualGame(game))
          : null,
    );
  }
}
