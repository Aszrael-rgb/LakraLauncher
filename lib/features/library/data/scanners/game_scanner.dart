import 'dart:io';

import 'package:lakra_launcher/features/library/data/manual_game_store.dart';
import 'package:lakra_launcher/features/library/data/scanners/custom_folder_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/epic_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/registry_platforms.dart';
import 'package:lakra_launcher/features/library/data/scanners/steam_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Reúne los juegos de todos los orígenes.
class GameScanner {
  GameScanner(this._manualGameStore);

  final ManualGameStore _manualGameStore;

  /// El orden importa: si dos orígenes dan el mismo id, gana el último.
  final List<PlatformScanner> _scanners = [
    SteamScanner(),
    EpicScanner(),
    ...registryScanners,
    CustomFolderScanner(),
  ];

  Future<List<Game>> scanInstalledGames() async {
    if (!Platform.isWindows) return const [];

    final gamesById = <String, Game>{};
    for (final scanner in _scanners) {
      for (final game in await scanner.scan()) {
        gamesById[game.id] = game;
      }
    }
    for (final game in await _manualGameStore.loadGames()) {
      gamesById[game.id] = game;
    }

    final games = gamesById.values.toList()
      ..sort(
        (left, right) =>
            left.name.toLowerCase().compareTo(right.name.toLowerCase()),
      );
    return games;
  }
}
