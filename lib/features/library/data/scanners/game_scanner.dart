import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:lakra_launcher/features/library/data/manual_game_store.dart';
import 'package:lakra_launcher/features/library/data/scanners/custom_folder_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/ea_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/epic_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/install_resolution.dart';
import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/registry_platforms.dart';
import 'package:lakra_launcher/features/library/data/scanners/steam_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Reúne los juegos de todos los orígenes.
///
/// Cada escaneo vuelve a leer todas las fuentes: al invalidar `gamesProvider`
/// (botón de actualizar, añadir o quitar un juego) aparecen los juegos nuevos
/// sin reiniciar la app.
class GameScanner {
  GameScanner(this._manualGameStore, {List<PlatformScanner>? scanners})
    : _scanners =
          scanners ??
          [
            SteamScanner(),
            EpicScanner(),
            EaScanner(),
            ...registryScanners,
            CustomFolderScanner(),
          ];

  final ManualGameStore _manualGameStore;

  /// El orden importa: si dos orígenes dan el mismo juego (misma carpeta o
  /// mismo ejecutable), se queda el primero; un juego de EA comprado en Epic
  /// se abre así con Epic. Con el mismo id, gana el último.
  final List<PlatformScanner> _scanners;

  Future<List<Game>> scanInstalledGames() async {
    if (!Platform.isWindows) return const [];

    final scanned = <List<Game>>[];
    for (final scanner in _scanners) {
      try {
        scanned.add(await scanner.scan());
      } catch (error, stackTrace) {
        // Un origen roto no debe dejar la biblioteca vacía.
        debugPrint('[Lakra scan] falló ${scanner.runtimeType}: $error');
        debugPrintStack(stackTrace: stackTrace, maxFrames: 5);
      }
    }
    List<Game> manual;
    try {
      manual = await _manualGameStore.loadGames();
    } catch (error) {
      debugPrint('[Lakra scan] no se pudieron leer los juegos manuales: $error');
      manual = const [];
    }
    return mergeScannedGames(scanned, manual);
  }
}

/// Une los juegos de varias fuentes sin repetirlos.
///
/// - Mismo id: gana la última aparición (como hasta ahora).
/// - Misma carpeta de instalación o mismo ejecutable con distinto id: se queda
///   el de la fuente que va antes.
/// - Un juego añadido a mano tapa al detectado que apunta al mismo archivo.
Future<List<Game>> mergeScannedGames(
  List<List<Game>> scannedBySource,
  List<Game> manualGames, {
  void Function(String message)? log,
}) async {
  final write = log ?? (String message) => debugPrint('[Lakra scan] $message');

  final byId = <String, Game>{};
  for (final source in scannedBySource) {
    for (final game in source) {
      byId.remove(game.id);
      byId[game.id] = game;
    }
  }

  final manualTargets = <String>{
    for (final game in manualGames)
      if (_looksLikePath(game.launchTarget))
        await canonicalKey(game.launchTarget),
  };

  final seen = <String>{};
  final games = <String, Game>{};
  // Se recorre en el orden de las fuentes, no en el de inserción en [byId].
  for (final source in scannedBySource) {
    for (final candidate in source) {
      final game = byId[candidate.id];
      if (game == null || games.containsKey(game.id)) continue;
      if (!identical(game, candidate)) continue;
      final keys = await _identityKeys(game);
      if (keys.any(manualTargets.contains)) {
        write('"${game.name}" (${game.platform.label}) ya está añadido a mano');
        continue;
      }
      if (keys.any(seen.contains)) {
        write(
          '"${game.name}" (${game.platform.label}) repetido: otra fuente ya '
          'tiene la misma carpeta o ejecutable',
        );
        continue;
      }
      seen.addAll(keys);
      games[game.id] = game;
    }
  }
  for (final game in manualGames) {
    games[game.id] = game;
  }

  return games.values.toList()..sort(
    (left, right) =>
        left.name.toLowerCase().compareTo(right.name.toLowerCase()),
  );
}

Future<Set<String>> _identityKeys(Game game) async {
  return {
    if (game.installLocation case final install?)
      'dir:${await canonicalKey(install)}',
    if (_looksLikePath(game.launchTarget))
      await canonicalKey(game.launchTarget),
  };
}

bool _looksLikePath(String target) =>
    RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(target) || target.startsWith(r'\\');
