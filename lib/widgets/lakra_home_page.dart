import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:window_manager/window_manager.dart';

import '../models/game.dart';
import '../models/launcher_settings.dart';
import '../providers/library_providers.dart';
import '../providers/launcher_settings_provider.dart';
import '../services/gamepad_input.dart';
import '../services/catalog_source.dart';
import '../services/launcher_update_service.dart';
import 'game_detail_view.dart';
import 'gamepad_keyboard.dart';
import '../theme/lakra_colors.dart';
import '../providers/mode_provider.dart';
import 'big_picture_screen.dart';
import 'paper_kit.dart';
import 'poster_card.dart';
import 'ticket_row.dart';
import 'wall_header.dart';
import 'button_prompts.dart';
import 'corner_store_screen.dart';
import 'featured_door.dart';
import 'window_controls.dart';
import 'lakra_common.dart';
import 'main_layout.dart';
import 'settings_dialog.dart';

const _romExtensions = [
  'bin',
  'chd',
  'cia',
  'cue',
  'cso',
  'fds',
  'gb',
  'gba',
  'gbc',
  'iso',
  'md',
  'nds',
  'n64',
  'nes',
  'pce',
  'pbp',
  'rom',
  'rvz',
  'sfc',
  'smc',
  'sms',
  'wbfs',
  'wud',
  'wux',
  'zip',
  '7z',
  '3ds',
  'z64',
  'v64',
];

enum _LauncherSection { library, gameMarket }

const _wallTopPadding = 6.0;
const _wallRowGap = 28.0;
const _listTopPadding = 20.0;
const _listRowStride = 66.0 + 10.0;

/// Medidas del muro de carteles. El muro es perezoso (solo se construyen los
/// carteles visibles), así que la navegación con mando calcula posiciones a
/// partir de estas medidas en vez de leerlas de los widgets construidos.
class _WallGeometry {
  const _WallGeometry({
    required this.columns,
    required this.cardWidth,
    required this.cellHeight,
    required this.strideX,
    required this.strideY,
  });

  final int columns;
  final double cardWidth;
  final double cellHeight;
  final double strideX;
  final double strideY;

  Offset center(int index) => Offset(
    index % columns * strideX + cardWidth / 2,
    index ~/ columns * strideY + cellHeight / 2,
  );
}

class LakraHomePage extends ConsumerStatefulWidget {
  const LakraHomePage({super.key});

  @override
  ConsumerState<LakraHomePage> createState() => LakraHomePageState();
}

class LakraHomePageState extends ConsumerState<LakraHomePage> {
  final _updateService = LauncherUpdateService();
  final _searchController = TextEditingController();
  final _gameNameController = TextEditingController();
  final _searchFocus = FocusNode();
  final _detailScrollController = ScrollController();
  String? _launchError;
  String? _selectedGameId;
  int _selectedLibraryIndex = 0;
  _LauncherSection _activeSection = _LauncherSection.library;
  final Set<String> _loadingMetadata = {};
  final _wallScroll = ScrollController();
  final _listScroll = ScrollController();
  _WallGeometry? _wall;

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, _handleGamepadAction);
    unawaited(_checkForAppUpdate());
  }

  Future<void> _checkForAppUpdate() async {
    await Future<void>.delayed(const Duration(seconds: 8));
    if (!mounted) return;
    try {
      final release = await _updateService.checkForUpdate();
      if (release == null || !mounted) return;
      final install = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('LakraLauncher ${release.version} disponible'),
          content: Text(
            release.notes.isEmpty
                ? 'Hay una versión nueva. ¿Quieres descargarla e instalarla ahora?'
                : 'Hay una versión nueva. ¿Quieres descargarla e instalarla ahora?\n\n${release.notes}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Más tarde'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.system_update_alt_rounded),
              label: const Text('Actualizar'),
            ),
          ],
        ),
      );
      if (install == true && mounted) await _installAppUpdate(release);
    } catch (error) {
      debugPrint('No se pudo comprobar si hay actualizaciones: $error');
    }
  }

  Future<void> _installAppUpdate(LauncherRelease release) async {
    var loadingDialogOpen = true;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Text('Descargando LakraLauncher ${release.version}…'),
              ),
            ],
          ),
        ),
      ),
    );
    try {
      final installer = await _updateService.downloadInstaller(release);
      await CornerCatalogBackend.instance.stop();
      await Process.start(installer.path, const [
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/NORESTART',
        '/CLOSEAPPLICATIONS',
      ], mode: ProcessStartMode.detached);
      if (mounted) Navigator.of(context).pop();
      loadingDialogOpen = false;
      await windowManager.destroy();
    } catch (error) {
      if (loadingDialogOpen && mounted) Navigator.of(context).pop();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo instalar la actualización: $error'),
          ),
        );
      }
    }
  }

  bool _handleGamepadAction(GamepadAction action) {
    switch (action) {
      case GamepadAction.up:
      case GamepadAction.down:
      case GamepadAction.left:
      case GamepadAction.right:
        if (_activeSection == _LauncherSection.library &&
            _selectedGameId != null) {
          _scrollGameDetail(action);
        } else if (_activeSection == _LauncherSection.library) {
          _moveLibrarySelection(action);
        }
        return true;
      case GamepadAction.accept:
        if (_activeSection != _LauncherSection.library) return false;
        if (_selectedGameId != null) {
          final selected =
              ref
                  .read(presentedGamesProvider)
                  .valueOrNull
                  ?.where((game) => game.id == _selectedGameId)
                  .toList() ??
              const <Game>[];
          if (selected.isNotEmpty) unawaited(_launch(selected.first));
          return true;
        }
        final games = ref.read(filteredGamesProvider).valueOrNull;
        if (games != null && games.isNotEmpty) {
          final index = _selectedLibraryIndex
              .clamp(0, games.length - 1)
              .toInt();
          final viewMode =
              ref.read(launcherSettingsProvider).valueOrNull?.viewMode ??
              GameViewMode.grid;
          if (viewMode == GameViewMode.list) {
            unawaited(_launch(games[index]));
          } else {
            setState(() => _selectedGameId = games[index].id);
          }
        }
        return true;
      case GamepadAction.back:
        if (_selectedGameId != null) {
          setState(() => _selectedGameId = null);
        }
        return true;
      case GamepadAction.keyboard:
        if (_activeSection != _LauncherSection.library ||
            _selectedGameId != null) {
          return false;
        }
        unawaited(
          showGamepadKeyboard(
            context,
            controller: _searchController,
            accent:
                ref.read(launcherSettingsProvider).valueOrNull?.accentColor ??
                Theme.of(context).colorScheme.primary,
            onChanged: _onLibrarySearchChanged,
          ),
        );
        return true;
      case GamepadAction.leftShoulder:
        _onTab((_currentTab - 1).clamp(0, 2));
        return true;
      case GamepadAction.rightShoulder:
        _onTab((_currentTab + 1).clamp(0, 2));
        return true;
      case GamepadAction.bigPicture:
        unawaited(_setMode(LauncherMode.bigPicture));
        return true;
    }
  }

  void _moveLibrarySelection(GamepadAction action) {
    final games = ref.read(filteredGamesProvider).valueOrNull;
    if (games == null || games.isEmpty) return;

    final viewMode =
        ref.read(launcherSettingsProvider).valueOrNull?.viewMode ??
        GameViewMode.grid;
    final from = _selectedLibraryIndex.clamp(0, games.length - 1).toInt();
    var next = from;
    if (viewMode == GameViewMode.list) {
      next = switch (action) {
        GamepadAction.up => from - 1,
        GamepadAction.down => from + 1,
        _ => from,
      }.clamp(0, games.length - 1).toInt();
    } else {
      next = _spatialNeighbor(games, from, action) ?? from;
    }
    if (next == from) return;

    setState(() => _selectedLibraryIndex = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final wall = _wall;
      if (viewMode == GameViewMode.list) {
        _revealRow(
          _listScroll,
          top: _listTopPadding + next * _listRowStride,
          extent: _listRowStride - 10,
        );
      } else if (wall != null) {
        _revealRow(
          _wallScroll,
          top: _wallTopPadding + next ~/ wall.columns * wall.strideY,
          extent: wall.cellHeight,
        );
      }
    });
  }

  /// Desplaza [controller] lo justo para que la fila [top]..[top]+[extent]
  /// quede visible. Funciona con filas aún sin construir (listas perezosas).
  void _revealRow(
    ScrollController controller, {
    required double top,
    required double extent,
  }) {
    if (!controller.hasClients) return;
    final position = controller.position;
    const margin = 24.0;
    final double target;
    if (top - margin < position.pixels) {
      target = top - margin;
    } else if (top + extent + margin >
        position.pixels + position.viewportDimension) {
      target = top + extent + margin - position.viewportDimension;
    } else {
      return;
    }
    unawaited(
      controller.animateTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      ),
    );
  }

  /// Se navega por posición en el muro (calculada con [_WallGeometry]): se
  /// elige el vecino más cercano en la dirección pedida.
  int? _spatialNeighbor(List<Game> games, int from, GamepadAction action) {
    final wall = _wall;
    final horizontal =
        action == GamepadAction.left || action == GamepadAction.right;
    int? fallback() => horizontal
        ? (from + (action == GamepadAction.left ? -1 : 1))
              .clamp(0, games.length - 1)
              .toInt()
        : null;
    if (wall == null) return fallback();

    final origin = wall.center(from);
    int? best;
    var bestScore = double.infinity;
    for (var i = 0; i < games.length; i++) {
      if (i == from) continue;
      final center = wall.center(i);
      final dx = center.dx - origin.dx;
      final dy = center.dy - origin.dy;
      final (primary, cross) = switch (action) {
        GamepadAction.up => (-dy, dx.abs()),
        GamepadAction.down => (dy, dx.abs()),
        GamepadAction.left => (-dx, dy.abs()),
        _ => (dx, dy.abs()),
      };
      if (primary < 12) continue;
      final score = primary + cross * 2.4;
      if (score < bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best ?? fallback();
  }

  void _scrollGameDetail(GamepadAction action) {
    if (!_detailScrollController.hasClients ||
        action == GamepadAction.left ||
        action == GamepadAction.right) {
      return;
    }
    final position = _detailScrollController.position;
    final delta = action == GamepadAction.up ? -260.0 : 260.0;
    unawaited(
      _detailScrollController.animateTo(
        (position.pixels + delta)
            .clamp(position.minScrollExtent, position.maxScrollExtent)
            .toDouble(),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      ),
    );
  }

  void focusSearch() => _searchFocus.requestFocus();

  Future<void> _launch(Game game) async {
    setState(() => _launchError = null);
    try {
      await ref.read(gameLauncherProvider).launch(game);
      // Como los launchers de escritorio: se minimiza mientras juegas.
      await windowManager.minimize();
    } catch (error) {
      if (mounted) setState(() => _launchError = error.toString());
    }
  }

  Future<void> _addManualGames() async {
    final isEmulatorGame = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Añadir juego'),
        content: const Text('¿Qué tipo de juego quieres añadir?'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(dialogContext, false),
            icon: const Icon(Icons.sports_esports_outlined),
            label: const Text('Juego normal'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.gamepad_rounded),
            label: const Text('Juego de emulador'),
          ),
        ],
      ),
    );
    if (!mounted || isEmulatorGame == null) return;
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
        allowedExtensions: const ['exe', 'lnk', 'url', 'bat', 'cmd'],
        dialogTitle: 'Añadir juegos a Lakra Launcher',
      );
      if (selection.isEmpty || !mounted) return;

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
            if (!mounted) return;
            await _fetchSteamMetadata(game);
          }
        }());
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'No se añadieron archivos nuevos.'
                : 'Se añadieron $added ${added == 1 ? 'juego' : 'juegos'}.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudieron añadir los juegos: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _addEmulatedGame() async {
    try {
      final emulatorSelection = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['exe'],
        dialogTitle: 'Seleccionar emulador',
      );
      final emulatorPath = emulatorSelection?.path;
      if (emulatorPath == null || !mounted) return;

      final romSelection = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _romExtensions,
        dialogTitle: 'Seleccionar ROM',
      );
      final romPath = romSelection?.path;
      if (romPath == null || !mounted) return;

      final added = await ref
          .read(manualGameStoreProvider)
          .addEmulatedGame(romPath: romPath, emulatorPath: emulatorPath);
      if (!mounted) return;
      if (!added) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ese juego ya está en la biblioteca.')),
        );
        return;
      }

      ref.invalidate(gamesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Juego de emulador añadido.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo añadir el juego: $error')),
        );
      }
    }
  }

  Future<void> _fetchSteamMetadata(
    Game game, {
    String? title,
    bool showFailure = false,
  }) async {
    final query = (title ?? game.displayName).trim();
    if (query.isEmpty) return;
    if (mounted) setState(() => _loadingMetadata.add(game.id));
    try {
      final result = await ref
          .read(steamMetadataServiceProvider)
          .searchGame(query);
      if (result == null) {
        if (showFailure && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se encontró una ficha válida en Steam Store.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
      await ref
          .read(gamePresentationStoreProvider)
          .setSteamMetadata(
            game.id,
            steamName: result.name,
            steamAppId: result.appId,
            coverUrl: result.headerImage.toString(),
          );
      ref.invalidate(presentedGamesProvider);
    } catch (error) {
      debugPrint('No se pudieron actualizar los metadatos desde Steam: $error');
      if (showFailure && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudieron actualizar los datos desde Steam: $error',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMetadata.remove(game.id));
    }
  }

  Future<void> _refreshSteamMetadata(Game game) async {
    final title = game.platform == GamePlatform.emulator
        ? game.displayNameOverride?.trim()
        : game.displayName;
    if (title == null || title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Asigna primero un nombre al juego desde “Editar nombre y portada”.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await _fetchSteamMetadata(game, title: title, showFailure: true);
  }

  Future<void> _removeManualGame(Game game) async {
    await ref.read(manualGameStoreProvider).remove(game.launchTarget);
    ref.invalidate(gamesProvider);
  }

  Future<void> _toggleFavorite(Game game) async {
    await ref
        .read(gamePresentationStoreProvider)
        .setFavorite(game.id, !game.isFavorite);
    ref.invalidate(presentedGamesProvider);
  }

  Future<void> _editGame(Game game) async {
    final nameController = _gameNameController..text = game.displayName;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Personalizar ${game.displayName}'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nombre en el launcher',
                ),
              ),
              const SizedBox(height: 12),
              if (game.coverPath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(game.coverPath!),
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 40,
                      child: Text('No se pudo cargar la portada'),
                    ),
                  ),
                )
              else if (game.automaticCoverUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    game.automaticCoverUrl!,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 40,
                      child: Text('Portada automática no disponible'),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => unawaited(
                      _fetchSteamMetadata(
                        game,
                        title: nameController.text,
                        showFailure: true,
                      ),
                    ),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Buscar carátula en Steam'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selection = await FilePicker.pickFile(
                        type: FileType.custom,
                        allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
                        dialogTitle: 'Elegir portada',
                      );
                      final path = selection?.path;
                      if (path == null) return;
                      try {
                        await ref
                            .read(gamePresentationStoreProvider)
                            .setCover(game.id, path);
                        ref.invalidate(presentedGamesProvider);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (error) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                'No se pudo guardar la portada: $error',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Elegir portada'),
                  ),
                  if (game.coverPath != null)
                    TextButton(
                      onPressed: () async {
                        await ref
                            .read(gamePresentationStoreProvider)
                            .clearCover(game.id);
                        ref.invalidate(presentedGamesProvider);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      },
                      child: const Text('Quitar portada'),
                    ),
                ],
              ),
              if (game.platform == GamePlatform.steam)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Steam carga automáticamente su portada cuando está disponible.',
                    style: TextStyle(fontSize: 11, color: LakraColors.muted),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final displayName = nameController.text.trim();
              await ref
                  .read(gamePresentationStoreProvider)
                  .setDisplayName(game.id, displayName);
              ref.invalidate(presentedGamesProvider);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (game.platform == GamePlatform.emulator &&
                  displayName.isNotEmpty) {
                await _fetchSteamMetadata(game, title: displayName);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _openSettings() {
    showDialog<void>(context: context, builder: (_) => const SettingsDialog());
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    _updateService.close();
    _searchController.dispose();
    _gameNameController.dispose();
    _searchFocus.dispose();
    _detailScrollController.dispose();
    _wallScroll.dispose();
    _listScroll.dispose();
    super.dispose();
  }

  int get _currentTab => _activeSection == _LauncherSection.gameMarket
      ? 2
      : ref.read(favoritesOnlyProvider)
      ? 1
      : 0;

  void _onTab(int tab) {
    ref.read(favoritesOnlyProvider.notifier).state = tab == 1;
    setState(() {
      _activeSection = tab == 2
          ? _LauncherSection.gameMarket
          : _LauncherSection.library;
      _selectedGameId = null;
      _selectedLibraryIndex = 0;
    });
  }

  Future<void> _setMode(LauncherMode mode) async {
    if (ref.read(launcherModeProvider) == mode) return;
    ref.read(launcherModeProvider.notifier).state = mode;
    final fullScreen = ref
        .read(launcherSettingsProvider)
        .valueOrNull
        ?.fullScreen;
    try {
      await windowManager.setFullScreen(
        mode == LauncherMode.bigPicture || (fullScreen ?? false),
      );
      if (mode == LauncherMode.desktop && !(fullScreen ?? false)) {
        await windowManager.setAlignment(Alignment.center);
      }
    } catch (error) {
      debugPrint('No se pudo cambiar el modo de ventana: $error');
    }
    if (mounted) setState(() => _selectedGameId = null);
  }

  Widget _buildTopBar(
    AsyncValue<List<Game>> allGames,
    List<String> tags,
    String selectedTag,
    GameViewMode viewMode,
    Color accentColor,
    String query,
  ) {
    final summary = allGames.when(
      data: (items) =>
          '${items.length} ${items.length == 1 ? 'JUEGO' : 'JUEGOS'}',
      loading: () => 'ESCANEANDO',
      error: (_, _) => 'ERROR AL CARGAR',
    );
    return WallHeader(
      accent: accentColor,
      tab: _currentTab,
      onTab: _onTab,
      searchController: _searchController,
      searchFocus: _searchFocus,
      hasQuery: query.isNotEmpty,
      onSearchChanged: _onLibrarySearchChanged,
      onSearchSubmitted: (_) {
        final visible = ref.read(filteredGamesProvider).valueOrNull;
        if (visible != null && visible.isNotEmpty) {
          unawaited(_launch(visible.first));
        }
      },
      onKeyboard: () => showGamepadKeyboard(
        context,
        controller: _searchController,
        accent: accentColor,
        onChanged: _onLibrarySearchChanged,
      ),
      onClearSearch: () {
        _searchController.clear();
        _onLibrarySearchChanged('');
      },
      onRefresh: () => ref.invalidate(gamesProvider),
      onAdd: _addManualGames,
      onBigPicture: () => unawaited(_setMode(LauncherMode.bigPicture)),
      onSettings: _openSettings,
      genreLabel: selectedTag == 'All'
          ? 'Géneros · ${tags.length}'
          : selectedTag,
      onGenre: () => _openGenrePicker(tags, selectedTag, accentColor),
      viewMode: viewMode,
      onViewMode: (mode) =>
          ref.read(launcherSettingsProvider.notifier).setViewMode(mode),
      summary: summary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(filteredGamesProvider);
    final allGames = ref.watch(presentedGamesProvider);
    final library = allGames.valueOrNull ?? const <Game>[];
    Game? selectedGame;
    for (final game in library) {
      if (game.id == _selectedGameId) selectedGame = game;
    }
    final query = ref.watch(searchQueryProvider);
    final selectedTag = ref.watch(selectedTagProvider);
    ref.watch(favoritesOnlyProvider);
    final mode = ref.watch(launcherModeProvider);
    final tags = library.expand((game) => game.tags).toSet().toList()..sort();
    if (selectedTag != 'All' && !tags.contains(selectedTag)) {
      tags.insert(0, selectedTag);
    }
    final settings =
        ref.watch(launcherSettingsProvider).valueOrNull ??
        LauncherSettings.defaults;
    final accentColor = settings.accentColor;
    final bigPicture = mode == LauncherMode.bigPicture;

    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: Colors.transparent,
          body: MainLayout(
            child: ColoredBox(
              color: const Color(0xFF14110B),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: WallPainter()),
                      ),
                    ),
                    if (settings.backgroundPath case final backgroundPath?)
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.4,
                          child: Image.file(
                            File(backgroundPath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.expand(),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      // Cambio de modo: Big Picture entra creciendo desde el
                      // centro y el escritorio vuelve con un fundido.
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 520),
                        reverseDuration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.9,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: bigPicture
                            ? KeyedSubtree(
                                key: const ValueKey('mode-bigpicture'),
                                child: Column(
                                  children: [
                                    const WindowTitleBar(),
                                    Expanded(
                                      child: BigPictureScreen(
                                        onExit: () => unawaited(
                                          _setMode(LauncherMode.desktop),
                                        ),
                                        onLaunch: (game) =>
                                            unawaited(_launch(game)),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : KeyedSubtree(
                                key: const ValueKey('mode-desktop'),
                                child: Column(
                                  children: [
                                    const WindowTitleBar(),
                                    _buildTopBar(
                                      allGames,
                                      tags,
                                      selectedTag,
                                      settings.viewMode,
                                      accentColor,
                                      query,
                                    ),
                                    Expanded(
                                      child: _buildBody(
                                        games,
                                        selectedGame,
                                        settings,
                                        accentColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Positioned.fill(child: LightsOnOverlay()),
      ],
    );
  }

  Widget _buildBody(
    AsyncValue<List<Game>> games,
    Game? selectedGame,
    LauncherSettings settings,
    Color accentColor,
  ) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 460),
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.07, 0.015),
            end: Offset.zero,
          ).animate(animation),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.965, end: 1).animate(animation),
            child: child,
          ),
        ),
      ),
      child: _activeSection == _LauncherSection.gameMarket
          ? CornerStoreScreen(
              key: const ValueKey('corner-store'),
              onBack: () => _onTab(0),
            )
          : selectedGame == null
          ? Column(
              key: const ValueKey('library'),
              children: [
                Expanded(
                  child: _buildResults(games, settings.viewMode, accentColor),
                ),
                _buildFooter(),
              ],
            )
          : GameDetailView(
              key: ValueKey('detail:${selectedGame.id}'),
              game: selectedGame,
              accentColor: accentColor,
              scrollController: _detailScrollController,
              onBack: () => setState(() => _selectedGameId = null),
              onPlay: () => unawaited(_launch(selectedGame)),
              onRefreshMetadata: () =>
                  unawaited(_refreshSteamMetadata(selectedGame)),
              metadataBusy: _loadingMetadata.contains(selectedGame.id),
            ),
    );
  }

  Future<void> _openGenrePicker(
    List<String> tags,
    String selectedTag,
    Color accentColor,
  ) async {
    final controller = TextEditingController();
    final options = ['All', ...tags.where((tag) => tag != 'All')];
    var selectedOptionIndex = options
        .indexOf(selectedTag)
        .clamp(0, options.length - 1)
        .toInt();
    VoidCallback? refreshPicker;
    final gamepadOwner = Object();
    GamepadInput.register(gamepadOwner, (action) {
      final matches = options
          .where(
            (tag) => tag.toLowerCase().contains(
              controller.text.trim().toLowerCase(),
            ),
          )
          .toList();
      if (action == GamepadAction.keyboard) {
        unawaited(
          showGamepadKeyboard(
            context,
            controller: controller,
            accent: accentColor,
            onChanged: (_) => refreshPicker?.call(),
          ),
        );
      } else if (action == GamepadAction.back) {
        Navigator.of(context).maybePop();
      } else if (action == GamepadAction.up || action == GamepadAction.left) {
        if (matches.isNotEmpty) {
          selectedOptionIndex = (selectedOptionIndex - 1)
              .clamp(0, matches.length - 1)
              .toInt();
          refreshPicker?.call();
        }
      } else if (action == GamepadAction.down ||
          action == GamepadAction.right) {
        if (matches.isNotEmpty) {
          selectedOptionIndex = (selectedOptionIndex + 1)
              .clamp(0, matches.length - 1)
              .toInt();
          refreshPicker?.call();
        }
      } else if (action == GamepadAction.accept && matches.isNotEmpty) {
        ref.read(selectedTagProvider.notifier).state =
            matches[selectedOptionIndex.clamp(0, matches.length - 1).toInt()];
        Navigator.of(context).maybePop();
      }
      return true;
    });
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) {
            refreshPicker = () => setDialogState(() {});
            final query = controller.text.trim().toLowerCase();
            final matches = options
                .where((tag) => tag.toLowerCase().contains(query))
                .toList();
            final highlighted = matches.isEmpty
                ? null
                : matches[selectedOptionIndex.clamp(0, matches.length - 1)];
            final grouped = <String, List<String>>{};
            for (final tag in matches.where((tag) => tag != 'All')) {
              final initial = tag.substring(0, 1).toUpperCase();
              grouped.putIfAbsent(initial, () => []).add(tag);
            }

            Widget optionTile(String tag) => ListTile(
              dense: true,
              selected: highlighted == tag,
              leading: Icon(
                tag == 'All' ? Icons.apps_rounded : Icons.sell_outlined,
                size: 17,
                color: highlighted == tag ? LakraColors.red : LakraColors.muted,
              ),
              title: Text(tag == 'All' ? 'Todos los géneros' : tag),
              trailing: highlighted == tag
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: LakraColors.red,
                    )
                  : null,
              onTap: () {
                ref.read(selectedTagProvider.notifier).state = tag;
                Navigator.pop(dialogContext);
              },
            );

            return Dialog(
              backgroundColor: LakraColors.paper,
              child: SizedBox(
                width: 440,
                height: 520,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Elegir género',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cerrar géneros',
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      TextField(
                        controller: controller,
                        autofocus: true,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Buscar entre ${tags.length} géneros',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'Abrir teclado en pantalla (X)',
                            onPressed: () => showGamepadKeyboard(
                              context,
                              controller: controller,
                              accent: accentColor,
                              onChanged: (_) => setDialogState(() {}),
                            ),
                            icon: const Icon(Icons.keyboard_alt_outlined),
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: matches.isEmpty
                            ? const Center(
                                child: Text(
                                  'No hay géneros que coincidan.',
                                  style: TextStyle(color: LakraColors.muted),
                                ),
                              )
                            : ListView(
                                children: [
                                  if (matches.contains('All'))
                                    optionTile('All'),
                                  for (final entry in grouped.entries) ...[
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        12,
                                        12,
                                        3,
                                      ),
                                      child: Text(
                                        entry.key,
                                        style: TextStyle(
                                          color: accentColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    for (final tag in entry.value)
                                      optionTile(tag),
                                  ],
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    } finally {
      GamepadInput.unregister(gamepadOwner);
      controller.dispose();
    }
  }

  void _onLibrarySearchChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
    if (_launchError != null) setState(() => _launchError = null);
    _selectedLibraryIndex = 0;
  }

  Widget _buildResults(
    AsyncValue<List<Game>> games,
    GameViewMode viewMode,
    Color accentColor,
  ) {
    return games.when(
      loading: () => _buildSkeletons(),
      error: (error, _) => EmptyState(
        icon: Icons.warning_amber_rounded,
        title: 'No se pudo leer la biblioteca',
        detail: error.toString(),
      ),
      data: (items) {
        if (items.isEmpty) {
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
        if (viewMode == GameViewMode.list) {
          return ListView.separated(
            controller: _listScroll,
            padding: const EdgeInsets.fromLTRB(
              30,
              _listTopPadding,
              30,
              20,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => PasteIn(
              index: index,
              startAngle: 0.02,
              child: SizedBox(
                height: 66,
                child: _ticketRow(
                  items[index],
                  accentColor,
                  selected: index == _selectedLibraryIndex,
                ),
              ),
            ),
          );
        }

        // Muro de carteles a la izquierda y, si hay espacio, la persiana con
        // el juego enfocado a la derecha (como un menú de consola).
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            final doorWidth = wide
                ? (constraints.maxWidth * 0.4).clamp(330.0, 470.0)
                : 0.0;
            final boardWidth = constraints.maxWidth - doorWidth;
            const gap = 22.0;
            final columns = boardWidth >= 760 ? 4 : 3;
            final cellWidth = (boardWidth - 64 - gap * (columns - 1)) / columns;
            final cardWidth = cellWidth.clamp(110.0, 190.0).toDouble();
            // Altura de una celda: portada 2:3 + marco, título (2 líneas) y
            // etiqueta de plataforma. Una estimación algo corta solo reduce el
            // hueco entre filas; el cartel no se recorta (Clip.none).
            final cellHeight = (cardWidth - 18.4) * 1.5 + 98;
            _wall = _WallGeometry(
              columns: columns,
              cardWidth: cardWidth,
              cellHeight: cellHeight,
              strideX: cellWidth + gap,
              strideY: cellHeight + _wallRowGap,
            );
            final selectedIndex = _selectedLibraryIndex
                .clamp(0, items.length - 1)
                .toInt();
            final focused = items[selectedIndex];
            // Rejilla perezosa: solo se construyen (y decodifican portadas de)
            // los carteles visibles, aunque la biblioteca tenga cientos.
            final board = CustomScrollView(
              controller: _wallScroll,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    32,
                    _wallTopPadding,
                    32,
                    30,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: _wallRowGap,
                      mainAxisExtent: cellHeight,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final row = index ~/ columns;
                      final card = _posterCard(
                        items[index],
                        accentColor,
                        index: index,
                        width: cardWidth,
                        selected: index == selectedIndex,
                      );
                      // La entrada "pegado en la pared" solo en las primeras
                      // filas: en las demás se repetiría al hacer scroll.
                      return Align(
                        alignment: Alignment.topLeft,
                        child: row < 4
                            ? PasteIn(index: index % columns + row, child: card)
                            : card,
                      );
                    }, childCount: items.length),
                  ),
                ),
              ],
            );
            if (!wide) return board;
            return Row(
              children: [
                Expanded(child: board),
                SizedBox(
                  width: doorWidth,
                  child: FeaturedDoor(
                    game: focused,
                    accent: accentColor,
                    onPlay: () => unawaited(_launch(focused)),
                    onDetails: () =>
                        setState(() => _selectedGameId = focused.id),
                    onToggleFavorite: () => unawaited(_toggleFavorite(focused)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSkeletons() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 30, 32, 30),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 30,
        runSpacing: 34,
        children: [
          for (var i = 0; i < 8; i++)
            Pulse(
              child: Transform.rotate(
                angle: Jitter('skeleton$i').range(-0.04, 0.04),
                child: Container(
                  width: posterBaseWidth,
                  height: posterBaseWidth * 1.5 + 50,
                  decoration: BoxDecoration(
                    color: LakraColors.paper.withValues(alpha: 0.7),
                    border: Border.all(
                      color: LakraColors.inkSoft.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _posterCard(
    Game game,
    Color accentColor, {
    required int index,
    required double width,
    bool selected = false,
  }) {
    return MouseRegion(
      onEnter: (_) {
        if (_selectedLibraryIndex != index) {
          setState(() => _selectedLibraryIndex = index);
        }
      },
      child: PosterCard(
        game: game,
        accentColor: accentColor,
        selected: selected,
        width: width,
        dimmed: true,
        onTap: () => setState(() => _selectedGameId = game.id),
        onEdit: () => unawaited(_editGame(game)),
        onToggleFavorite: () => unawaited(_toggleFavorite(game)),
        onRemove: game.isManual
            ? () => unawaited(_removeManualGame(game))
            : null,
      ),
    );
  }

  Widget _ticketRow(Game game, Color accentColor, {bool selected = false}) {
    return TicketRow(
      game: game,
      accentColor: accentColor,
      selected: selected,
      onTap: () => unawaited(_launch(game)),
      onEdit: () => unawaited(_editGame(game)),
      onToggleFavorite: () => unawaited(_toggleFavorite(game)),
      onRemove: game.isManual ? () => unawaited(_removeManualGame(game)) : null,
    );
  }

  Widget _buildFooter() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: const BoxDecoration(
        color: LakraColors.ink,
        boxShadow: [
          BoxShadow(
            color: Color(0xB3000000),
            blurRadius: 22,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _launchError != null
                ? Text(
                    _launchError!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: LakraFonts.label,
                      color: Color(0xFFFF8A80),
                      fontSize: LakraText.caption,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : const ButtonPromptBar(
                    onDark: true,
                    prompts: [
                      ('A', 'Abrir'),
                      ('X', 'Buscar'),
                      ('LB/RB', 'Pestañas'),
                      ('Start+Back', 'Big Picture'),
                    ],
                  ),
          ),
          const KeyHint('ALT'),
          const SizedBox(width: 4),
          const KeyHint('SPACE'),
          const SizedBox(width: 8),
          const Text(
            'mostrar',
            style: TextStyle(
              fontFamily: LakraFonts.label,
              color: Colors.white,
              fontSize: LakraText.caption,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
