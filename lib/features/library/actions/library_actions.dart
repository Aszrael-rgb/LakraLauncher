import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/library/data/game_presentation_store.dart';
import 'package:lakra_launcher/features/library/data/supported_files.dart';
import 'package:lakra_launcher/features/library/dialogs/add_game_dialog.dart';
import 'package:lakra_launcher/features/library/dialogs/edit_game_dialog.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';

/// Todo lo que se puede hacer con los juegos de la biblioteca: añadir, editar,
/// quitar, marcar favoritos y buscar sus datos en Steam.
///
/// Usa el [context] y el [ref] de la pantalla principal, que siguen vivos
/// aunque se cierre el diálogo que pidió la acción.
class LibraryActions {
  LibraryActions(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  GamePresentationStore get _presentation =>
      ref.read(gamePresentationStoreProvider);

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> addGames() async {
    final isEmulatorGame = await showAddGameDialog(context);
    if (!context.mounted || isEmulatorGame == null) return;
    if (isEmulatorGame) {
      await _addEmulatedGame();
      return;
    }

    await _addRegularGames();
  }

  Future<void> _addRegularGames() async {
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: launchableExtensions,
        dialogTitle: 'Añadir juegos a Lakra Launcher',
        // Con dueño, el diálogo queda por delante del popup.
        windowsOptions: const WindowsOptions(lockParentWindow: true),
      );
      if (selection.isEmpty || !context.mounted) return;

      final paths = selection
          .map((file) => file.path)
          .whereType<String>()
          .toList();
      final added = await ref.read(manualGameStoreProvider).addFiles(paths);
      if (added > 0) {
        ref.invalidate(gamesProvider);
        final selectedPaths = paths
            .map((path) => File(path).absolute.path.toLowerCase())
            .toSet();
        final newGames = await ref.read(manualGameStoreProvider).loadGames();
        // Una a una: lanzar todas a la vez saturaba la API de Steam.
        final toFetch = newGames.where(
          (game) => selectedPaths.contains(game.launchTarget.toLowerCase()),
        );
        unawaited(() async {
          for (final game in toFetch) {
            if (!context.mounted) return;
            await fetchSteamMetadata(game);
          }
        }());
      }
      if (!context.mounted) return;
      _message(
        added == 0
            ? 'No se añadieron archivos nuevos.'
            : 'Se añadieron $added ${added == 1 ? 'juego' : 'juegos'}.',
      );
    } catch (error) {
      if (context.mounted) _message('No se pudieron añadir los juegos: $error');
    }
  }

  Future<void> _addEmulatedGame() async {
    try {
      final emulatorSelection = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['exe'],
        dialogTitle: 'Seleccionar emulador',
        // Con dueño, el diálogo queda por delante del popup.
        windowsOptions: const WindowsOptions(lockParentWindow: true),
      );
      final emulatorPath = emulatorSelection?.path;
      if (emulatorPath == null || !context.mounted) return;

      final romSelection = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: romExtensions,
        dialogTitle: 'Seleccionar ROM',
        // Con dueño, el diálogo queda por delante del popup.
        windowsOptions: const WindowsOptions(lockParentWindow: true),
      );
      final romPath = romSelection?.path;
      if (romPath == null || !context.mounted) return;

      final added = await ref
          .read(manualGameStoreProvider)
          .addEmulatedGame(romPath: romPath, emulatorPath: emulatorPath);
      if (!context.mounted) return;
      if (!added) {
        _message('Ese juego ya está en la biblioteca.');
        return;
      }

      ref.invalidate(gamesProvider);
      if (context.mounted) _message('Juego de emulador añadido.');
    } catch (error) {
      if (context.mounted) _message('No se pudo añadir el juego: $error');
    }
  }

  Future<void> fetchSteamMetadata(
    Game game, {
    String? title,
    bool showFailure = false,
  }) async {
    final query = (title ?? game.displayName).trim();
    if (query.isEmpty) return;
    if (context.mounted) _setLoading(game.id, true);
    try {
      final result = await ref
          .read(steamMetadataServiceProvider)
          .searchGame(query);
      if (result == null) {
        if (showFailure && context.mounted) {
          _message('No se encontró una ficha válida en Steam Store.');
        }
        return;
      }
      await _presentation.setSteamMetadata(
        game.id,
        steamName: result.name,
        steamAppId: result.appId,
        coverUrl: result.headerImage.toString(),
      );
      ref.invalidate(presentedGamesProvider);
    } catch (error) {
      debugPrint('No se pudieron actualizar los metadatos desde Steam: $error');
      if (showFailure && context.mounted) {
        _message('No se pudieron actualizar los datos desde Steam: $error');
      }
    } finally {
      if (context.mounted) _setLoading(game.id, false);
    }
  }

  void _setLoading(String gameId, bool loading) {
    final notifier = ref.read(loadingMetadataProvider.notifier);
    notifier.state = loading
        ? {...notifier.state, gameId}
        : notifier.state.difference({gameId});
  }

  /// Actualiza los datos de Steam a petición del usuario (botón de la ficha).
  Future<void> refreshSteamMetadata(Game game) async {
    final title = game.platform == GamePlatform.emulator
        ? game.displayNameOverride?.trim()
        : game.displayName;
    if (title == null || title.isEmpty) {
      _message(
        'Asigna primero un nombre al juego desde “Editar nombre y portada”.',
      );
      return;
    }
    await fetchSteamMetadata(game, title: title, showFailure: true);
  }

  Future<void> removeManualGame(Game game) async {
    await ref.read(manualGameStoreProvider).remove(game.launchTarget);
    ref.invalidate(gamesProvider);
  }

  Future<void> toggleFavorite(Game game) async {
    await _presentation.setFavorite(game.id, !game.isFavorite);
    ref.invalidate(presentedGamesProvider);
  }

  Future<void> edit(Game game) => showDialog<void>(
    context: context,
    builder: (_) => EditGameDialog(game: game, actions: this),
  );

  Future<void> rename(Game game, String displayName) async {
    await _presentation.setDisplayName(game.id, displayName);
    ref.invalidate(presentedGamesProvider);
  }

  Future<void> setCover(Game game, String path) async {
    await _presentation.setCover(game.id, path);
    ref.invalidate(presentedGamesProvider);
  }

  Future<void> clearCover(Game game) async {
    await _presentation.clearCover(game.id);
    ref.invalidate(presentedGamesProvider);
  }
}
