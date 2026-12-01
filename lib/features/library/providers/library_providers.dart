import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/library/data/game_launcher.dart';
import 'package:lakra_launcher/features/library/data/game_presentation_store.dart';
import 'package:lakra_launcher/features/library/data/manual_game_store.dart';
import 'package:lakra_launcher/features/library/data/scanners/game_scanner.dart';
import 'package:lakra_launcher/features/library/data/steam_metadata_service.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/providers/library_filter.dart';

final manualGameStoreProvider = Provider<ManualGameStore>(
  (ref) => ManualGameStore(),
);
final gameScannerProvider = Provider<GameScanner>(
  (ref) => GameScanner(ref.watch(manualGameStoreProvider)),
);
final gameLauncherProvider = Provider<GameLauncher>((ref) => GameLauncher());
final gamePresentationStoreProvider = Provider<GamePresentationStore>(
  (ref) => GamePresentationStore(),
);
final steamMetadataServiceProvider = Provider<SteamMetadataService>((ref) {
  final service = SteamMetadataService();
  ref.onDispose(service.close);
  return service;
});

final gamesProvider = FutureProvider<List<Game>>((ref) {
  return ref.watch(gameScannerProvider).scanInstalledGames();
});

final presentedGamesProvider = FutureProvider<List<Game>>((ref) async {
  final games = await ref.watch(gamesProvider.future);
  final metadata = await ref.watch(gamePresentationStoreProvider).loadAll();
  return [
    for (final game in games)
      if (metadata[game.id] case final override?)
        game.withPresentation(
          displayNameOverride: override.displayName,
          coverPath: override.coverPath,
          coverUrl: override.coverUrl,
          description: override.description,
          tags: override.tags,
          playTimeSeconds: override.playTimeSeconds,
          isFavorite: override.isFavorite,
          steamName: override.steamName,
          steamAppId: override.steamAppId,
        )
      else
        game,
  ];
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final favoritesOnlyProvider = StateProvider<bool>((ref) => false);
final selectedTagProvider = StateProvider<String>((ref) => 'All');

final filteredGamesProvider = Provider<AsyncValue<List<Game>>>((ref) {
  final games = ref.watch(presentedGamesProvider);
  final query = ref.watch(searchQueryProvider);
  final selectedTag = ref.watch(selectedTagProvider);
  final favoritesOnly = ref.watch(favoritesOnlyProvider);

  return games.whenData(
    (items) => filterGames(
      items,
      query: query,
      selectedTag: selectedTag,
      favoritesOnly: favoritesOnly,
    ),
  );
});

/// Juegos cuyos datos de Steam se están buscando ahora mismo.
final loadingMetadataProvider = StateProvider<Set<String>>((ref) => const {});
