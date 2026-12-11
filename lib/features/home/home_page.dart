import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/features/big_picture/big_picture_screen.dart';
import 'package:lakra_launcher/features/game_detail/game_detail_view.dart';
import 'package:lakra_launcher/features/home/providers/launcher_mode_provider.dart';
import 'package:lakra_launcher/features/home/widgets/header/wall_header.dart';
import 'package:lakra_launcher/features/home/widgets/home_background.dart';
import 'package:lakra_launcher/features/home/widgets/home_footer.dart';
import 'package:lakra_launcher/features/home/widgets/transitions.dart';
import 'package:lakra_launcher/features/library/actions/library_actions.dart';
import 'package:lakra_launcher/features/library/dialogs/genre_picker_dialog.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/navigation/library_selection.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';
import 'package:lakra_launcher/features/library/widgets/library_view.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/settings_dialog.dart';
import 'package:lakra_launcher/features/store/corner_store_screen.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';
import 'package:lakra_launcher/features/updates/update_prompt.dart';
import 'package:lakra_launcher/features/updates/download_manager_dialog.dart';
import 'package:lakra_launcher/features/updates/update_badge.dart';
import 'package:lakra_launcher/shared/animations/launch_sequence.dart';
import 'package:lakra_launcher/shared/animations/lights_on_overlay.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/shared/widgets/gamepad_keyboard.dart';
import 'package:lakra_launcher/shared/widgets/window_drag_strip.dart';

enum _LauncherSection { library, gameMarket }

/// Pantalla principal: reparte entre biblioteca, ficha, tienda y Big Picture.
class LakraHomePage extends ConsumerStatefulWidget {
  const LakraHomePage({super.key});

  @override
  ConsumerState<LakraHomePage> createState() => LakraHomePageState();
}

/// Estado de [LakraHomePage]: sección activa, selección y mando.
class LakraHomePageState extends ConsumerState<LakraHomePage> {
  late final LauncherUpdateService _updateService = ref.read(
    launcherUpdateServiceProvider,
  );
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _detailScrollController = ScrollController();
  final _selection = LibrarySelection();
  late final _actions = LibraryActions(context, ref);
  String? _launchError;
  String? _selectedGameId;
  Timer? _updateTimer;
  Timer? _playTimeTimer;
  String? _playTimeGameId;
  DateTime? _playTimeCheckpoint;
  Future<void> _playTimeSave = Future<void>.value();
  _LauncherSection _activeSection = _LauncherSection.library;

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, _handleGamepadAction);
    _updateTimer = Timer(const Duration(seconds: 8), () {
      if (!mounted) return;
      unawaited(checkForAppUpdate(context, _updateService));
      // El launcher vive en segundo plano durante días: vuelve a mirar de vez
      // en cuando para que el aviso aparezca sin reiniciarlo.
      _updateTimer = Timer.periodic(const Duration(hours: 6), (_) {
        if (mounted) unawaited(checkForAppUpdate(context, _updateService));
      });
    });
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    _updateTimer?.cancel();
    _playTimeTimer?.cancel();
    _selection.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _detailScrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- Mando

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
        _acceptLibrarySelection();
        return true;
      case GamepadAction.back:
        if (_selectedGameId != null) _closeDetails();
        return true;
      case GamepadAction.keyboard:
        if (_activeSection != _LauncherSection.library ||
            _selectedGameId != null) {
          return false;
        }
        unawaited(
          _openKeyboard(
            ref.read(launcherSettingsProvider).valueOrNull?.accentColor ??
                Theme.of(context).colorScheme.primary,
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

  GameViewMode get _viewMode =>
      ref.read(launcherSettingsProvider).valueOrNull?.viewMode ??
      GameViewMode.grid;

  void _moveLibrarySelection(GamepadAction action) {
    final games = ref.read(filteredGamesProvider).valueOrNull;
    if (games == null) return;
    _selection.move(action, games.length, _viewMode);
  }

  /// En la ficha lanza el juego; en el muro abre la ficha y en la lista lanza.
  void _acceptLibrarySelection() {
    if (_selectedGameId != null) {
      final games = ref.read(presentedGamesProvider).valueOrNull;
      final selected = _findGame(games, _selectedGameId);
      if (selected != null) unawaited(_launch(selected));
      return;
    }
    final games = ref.read(filteredGamesProvider).valueOrNull;
    if (games == null || games.isEmpty) return;
    final index = _selection.index.value.clamp(0, games.length - 1).toInt();
    if (_viewMode == GameViewMode.list) {
      unawaited(_launch(games[index]));
    } else {
      _openDetails(games[index]);
    }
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

  // -------------------------------------------------------------- Acciones

  void focusSearch() => _searchFocus.requestFocus();

  /// La ventana se oculta al lanzar un juego. Mientras está oculta se guarda
  /// el tiempo por tramos y se cierra la sesión al volver al launcher.
  void onLauncherFocused() => _finishPlaySession();

  void _startPlaySession(Game game) {
    _finishPlaySession();
    _playTimeGameId = game.id;
    _playTimeCheckpoint = DateTime.now();
    _playTimeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _savePlayTimeCheckpoint();
    });
  }

  void _savePlayTimeCheckpoint() {
    final gameId = _playTimeGameId;
    final checkpoint = _playTimeCheckpoint;
    if (gameId == null || checkpoint == null) return;
    final now = DateTime.now();
    _playTimeCheckpoint = now;
    final elapsed = now.difference(checkpoint);
    _playTimeSave = _playTimeSave
        .then((_) async {
          await ref
              .read(gamePresentationStoreProvider)
              .addPlayedTime(gameId, elapsed);
          ref.invalidate(presentedGamesProvider);
        })
        .catchError((Object error, StackTrace stack) {
          debugPrint('No se pudo guardar el tiempo jugado: $error');
        });
  }

  void _finishPlaySession() {
    if (_playTimeGameId == null) return;
    _playTimeTimer?.cancel();
    _playTimeTimer = null;
    _savePlayTimeCheckpoint();
    _playTimeGameId = null;
    _playTimeCheckpoint = null;
  }

  Game? _findGame(List<Game>? games, String? id) {
    for (final game in games ?? const <Game>[]) {
      if (game.id == id) return game;
    }
    return null;
  }

  void _openDetails(Game game) => setState(() => _selectedGameId = game.id);

  void _closeDetails() => setState(() => _selectedGameId = null);

  /// Esc vuelve de la ficha de un juego o, si no hay ficha, oculta el popup.
  void _dismiss() {
    if (_selectedGameId != null) {
      _closeDetails();
    } else {
      unawaited(windowManager.hide());
    }
  }

  bool get _calmMotion =>
      ref.read(reduceMotionProvider) ||
      MediaQuery.maybeDisableAnimationsOf(context) == true;

  Future<void> _launch(Game game) async {
    setState(() => _launchError = null);
    // El juego arranca ya; la secuencia solo acompaña hasta que se aparta el
    // popup. Con "Reducir animaciones" no se muestra.
    final sequence = _calmMotion
        ? null
        : LaunchSequence.show(context, game.name);
    try {
      await ref.read(gameLauncherProvider).launch(game);
      _startPlaySession(game);
      await sequence?.completed;
      // El popup se aparta mientras juegas.
      await windowManager.hide();
    } catch (error) {
      if (mounted) setState(() => _launchError = error.toString());
    } finally {
      sequence?.dismiss();
    }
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
      _selection.index.value = 0;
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
    if (mounted) _closeDetails();
  }

  void _openSettings() {
    showDialog<void>(context: context, builder: (_) => const SettingsDialog());
  }

  Future<void> _openKeyboard(Color accent) => showGamepadKeyboard(
    context,
    controller: _searchController,
    accent: accent,
    onChanged: _onSearchChanged,
  );

  void _onSearchChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
    if (_launchError != null) setState(() => _launchError = null);
    _selection.index.value = 0;
  }

  // ---------------------------------------------------------------- Vista

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(filteredGamesProvider);
    final allGames = ref.watch(presentedGamesProvider);
    final library = allGames.valueOrNull ?? const <Game>[];
    final selectedGame = _findGame(library, _selectedGameId);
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

    final page = Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: Colors.transparent,
          body: HomeBackground(
            imagePath: settings.backgroundPath,
            // Cambio de modo: Big Picture entra creciendo desde el centro y el
            // escritorio vuelve con un fundido.
            child: ModeSwitcher(
              child: mode == LauncherMode.bigPicture
                  ? KeyedSubtree(
                      key: const ValueKey('mode-bigpicture'),
                      child: Column(
                        children: [
                          const WindowDragStrip(),
                          Expanded(
                            child: BigPictureScreen(
                              onDownloads: () =>
                                  showDownloadManager(context, _updateService),
                              onExit: () =>
                                  unawaited(_setMode(LauncherMode.desktop)),
                              onLaunch: (game) => unawaited(_launch(game)),
                            ),
                          ),
                        ],
                      ),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('mode-desktop'),
                      child: Column(
                        children: [
                          const WindowDragStrip(),
                          _header(
                            allGames,
                            tags,
                            selectedTag,
                            settings.viewMode,
                            accentColor,
                            query,
                          ),
                          Container(height: 1, color: HeaderStyle.line),
                          Expanded(
                            child: SectionSwitcher(
                              child: _section(
                                games,
                                selectedGame,
                                settings.viewMode,
                                accentColor,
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

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _dismiss},
      child: page,
    );
  }

  Widget _header(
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
      onSearchChanged: _onSearchChanged,
      onSearchSubmitted: (_) {
        final visible = ref.read(filteredGamesProvider).valueOrNull;
        if (visible != null && visible.isNotEmpty) {
          unawaited(_launch(visible.first));
        }
      },
      onKeyboard: () => _openKeyboard(accentColor),
      onClearSearch: () {
        _searchController.clear();
        _onSearchChanged('');
      },
      onRefresh: () => ref.invalidate(gamesProvider),
      onAdd: _actions.addGames,
      onBigPicture: () => unawaited(_setMode(LauncherMode.bigPicture)),
      onSettings: _openSettings,
      onDownloads: () => showDownloadManager(context, _updateService),
      genreLabel: selectedTag == 'All'
          ? 'Géneros · ${tags.length}'
          : selectedTag,
      onGenre: () => showGenrePicker(
        context,
        tags: tags,
        selectedTag: selectedTag,
        accent: accentColor,
      ),
      viewMode: viewMode,
      onViewMode: (mode) =>
          ref.read(launcherSettingsProvider.notifier).setViewMode(mode),
      summary: summary,
    );
  }

  /// Lo que hay bajo la cabecera. Las claves distinguen cada sección para que
  /// [SectionSwitcher] anime el cambio.
  Widget _section(
    AsyncValue<List<Game>> games,
    Game? selectedGame,
    GameViewMode viewMode,
    Color accentColor,
  ) {
    if (_activeSection == _LauncherSection.gameMarket) {
      return CornerStoreScreen(
        key: const ValueKey('corner-store'),
        onBack: () => _onTab(0),
      );
    }
    if (selectedGame != null) {
      return GameDetailView(
        key: ValueKey('detail:${selectedGame.id}'),
        game: selectedGame,
        accentColor: accentColor,
        scrollController: _detailScrollController,
        onBack: _closeDetails,
        onPlay: () => unawaited(_launch(selectedGame)),
        onRefreshMetadata: () =>
            unawaited(_actions.refreshSteamMetadata(selectedGame)),
        metadataBusy: ref
            .watch(loadingMetadataProvider)
            .contains(selectedGame.id),
      );
    }
    return Column(
      key: const ValueKey('library'),
      children: [
        Expanded(
          child: LibraryView(
            games: games,
            viewMode: viewMode,
            accent: accentColor,
            selection: _selection,
            actions: _actions,
            onLaunch: (game) => unawaited(_launch(game)),
            onOpenDetails: _openDetails,
          ),
        ),
        HomeFooter(error: _launchError),
      ],
    );
  }
}
