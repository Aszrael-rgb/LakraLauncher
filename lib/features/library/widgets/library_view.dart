import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/library/actions/library_actions.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/navigation/library_selection.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';
import 'package:lakra_launcher/features/library/widgets/game_list.dart';
import 'package:lakra_launcher/features/library/widgets/library_skeleton.dart';
import 'package:lakra_launcher/features/library/widgets/poster_wall.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/shared/widgets/empty_state.dart';

/// Contenido de la biblioteca: cargando, error, vacía, lista o muro.
class LibraryView extends ConsumerWidget {
  const LibraryView({
    super.key,
    required this.games,
    required this.viewMode,
    required this.accent,
    required this.selection,
    required this.actions,
    required this.onLaunch,
    required this.onOpenDetails,
  });

  final AsyncValue<List<Game>> games;
  final GameViewMode viewMode;
  final Color accent;
  final LibrarySelection selection;
  final LibraryActions actions;
  final ValueChanged<Game> onLaunch;
  final ValueChanged<Game> onOpenDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return games.when(
      loading: () => const LibrarySkeleton(),
      error: (error, _) => EmptyState(
        icon: Icons.warning_amber_rounded,
        title: 'No se pudo leer la biblioteca',
        detail: error.toString(),
      ),
      data: (items) {
        if (items.isEmpty) return _empty(ref);
        if (viewMode == GameViewMode.list) {
          return GameList(
            games: items,
            accent: accent,
            selection: selection,
            actions: actions,
            onLaunch: onLaunch,
          );
        }
        return PosterWall(
          games: items,
          accent: accent,
          selection: selection,
          actions: actions,
          onLaunch: onLaunch,
          onOpenDetails: onOpenDetails,
        );
      },
    );
  }

  Widget _empty(WidgetRef ref) {
    final hasQuery = ref.read(searchQueryProvider).trim().isNotEmpty;
    final favorites = ref.read(favoritesOnlyProvider);
    return EmptyState(
      icon: hasQuery
          ? Icons.search_off_rounded
          : favorites
          ? Icons.star_outline_rounded
          : Icons.sports_esports_outlined,
      title: hasQuery
          ? 'Sin coincidencias'
          : favorites
          ? 'Aún no tienes favoritos'
          : 'Aún no hay juegos',
      detail: hasQuery
          ? 'Prueba con otro nombre.'
          : favorites
          ? 'Marca un juego con la estrella para verlo aquí.'
          : 'Añade un juego normal o una ROM para empezar tu colección.',
    );
  }
}
