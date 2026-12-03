import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/big_picture/widgets/big_picture_bottom_bar.dart';
import 'package:lakra_launcher/features/big_picture/widgets/big_picture_info.dart';
import 'package:lakra_launcher/features/big_picture/widgets/big_picture_top_bar.dart';
import 'package:lakra_launcher/features/big_picture/widgets/big_poster.dart';
import 'package:lakra_launcher/features/big_picture/widgets/empty_board.dart';
import 'package:lakra_launcher/features/big_picture/widgets/ghost_cover.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/shared/painters/wall_painter.dart';
import 'package:lakra_launcher/shared/widgets/gamepad_keyboard.dart';
import 'package:lakra_launcher/theme/motion.dart';

/// Modo Big Picture: una galería de carteles a pantalla completa pensada para
/// mando o TV. El juego enfocado se endereza y crece; el resto se inclina.
class BigPictureScreen extends ConsumerStatefulWidget {
  const BigPictureScreen({
    super.key,
    required this.onExit,
    required this.onLaunch,
    required this.onDownloads,
  });

  final VoidCallback onExit;
  final ValueChanged<Game> onLaunch;
  final VoidCallback onDownloads;

  @override
  ConsumerState<BigPictureScreen> createState() => _BigPictureScreenState();
}

class _BigPictureScreenState extends ConsumerState<BigPictureScreen> {
  final _focus = FocusNode();
  final _search = TextEditingController();
  PageController? _pages;
  double _fraction = 0.2;
  int _index = 0;
  bool get _favoritesOnly => ref.read(favoritesOnlyProvider);
  Timer? _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, _handleGamepad);
    _clock = Timer.periodic(
      const Duration(seconds: 20),
      (_) => mounted ? setState(() => _now = DateTime.now()) : null,
    );
  }

  List<Game> _games() =>
      ref.read(filteredGamesProvider).valueOrNull ?? const <Game>[];

  void _move(int delta) {
    final games = _games();
    if (games.isEmpty) return;
    final next = (_index + delta).clamp(0, games.length - 1);
    if (next == _index) return;
    setState(() => _index = next);
    final controller = _pages;
    if (controller != null && controller.hasClients) {
      unawaited(
        controller.animateToPage(
          next,
          duration: Motion.medium,
          curve: Curves.easeOutBack,
        ),
      );
    }
  }

  bool _handleGamepad(GamepadAction action) {
    switch (action) {
      case GamepadAction.left:
        _move(-1);
      case GamepadAction.right:
        _move(1);
      case GamepadAction.leftShoulder:
        _move(-5);
      case GamepadAction.rightShoulder:
        _move(5);
      case GamepadAction.up:
        _setFavoritesOnly(true);
      case GamepadAction.down:
        _setFavoritesOnly(false);
      case GamepadAction.accept:
        _launchCurrent();
      case GamepadAction.back:
      case GamepadAction.bigPicture:
        widget.onExit();
      case GamepadAction.keyboard:
        _openKeyboard();
    }
    return true;
  }

  void _setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    ref.read(favoritesOnlyProvider.notifier).state = value;
    setState(() => _index = 0);
    final controller = _pages;
    if (controller != null && controller.hasClients) controller.jumpToPage(0);
  }

  void _launchCurrent() {
    final games = _games();
    if (games.isEmpty) return;
    widget.onLaunch(games[_index.clamp(0, games.length - 1)]);
  }

  void _openKeyboard() {
    final accent = ref.read(launcherSettingsProvider).valueOrNull?.accentColor;
    unawaited(
      showGamepadKeyboard(
        context,
        controller: _search,
        accent: accent ?? Theme.of(context).colorScheme.primary,
        onChanged: (value) {
          ref.read(searchQueryProvider.notifier).state = value;
          setState(() => _index = 0);
        },
      ),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _move(-1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _setFavoritesOnly(true);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _setFavoritesOnly(false);
    } else if (key == LogicalKeyboardKey.enter) {
      _launchCurrent();
    } else if (key == LogicalKeyboardKey.escape) {
      widget.onExit();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    _clock?.cancel();
    _pages?.dispose();
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(launcherSettingsProvider).valueOrNull ??
        LauncherSettings.defaults;
    final accent = settings.accentColor;
    ref.watch(filteredGamesProvider);
    final favoritesOnly = ref.watch(favoritesOnlyProvider);
    final query = ref.watch(searchQueryProvider);
    final games = _games();
    final index = games.isEmpty ? 0 : _index.clamp(0, games.length - 1);
    final current = games.isEmpty ? null : games[index];

    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          // Barra superior (~70) + inferior (~64) + márgenes + bloque de info.
          final compact = height < 700;
          final coverHeight = (height - 70 - 64 - 54 - (compact ? 200 : 225))
              .clamp(110.0, 430.0);
          final coverWidth = coverHeight * 2 / 3;
          final fraction = ((coverWidth + 54) / width).clamp(0.12, 0.5);
          if (_pages == null || (fraction - _fraction).abs() > 0.001) {
            final old = _pages;
            if (old != null) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => old.dispose(),
              );
            }
            _fraction = fraction;
            _pages = PageController(
              viewportFraction: fraction,
              initialPage: index,
            );
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(child: CustomPaint(painter: WallPainter())),
              GhostCover(game: current),
              Column(
                children: [
                  BigPictureTopBar(
                    query: query,
                    favoritesOnly: favoritesOnly,
                    now: _now,
                    count: games.length,
                    onDownloads: widget.onDownloads,
                  ),
                  Expanded(
                    child: games.isEmpty
                        ? EmptyBoard(
                            title: favoritesOnly
                                ? 'Aún no tienes favoritos'
                                : 'No hay juegos',
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: coverHeight + 54,
                                child: PageView.builder(
                                  controller: _pages,
                                  itemCount: games.length,
                                  physics: const NeverScrollableScrollPhysics(),
                                  clipBehavior: Clip.none,
                                  itemBuilder: (context, i) => BigPoster(
                                    game: games[i],
                                    page: i,
                                    controller: _pages!,
                                    accent: accent,
                                    width: coverWidth,
                                    height: coverHeight,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              BigPictureInfo(
                                game: current!,
                                compact: compact,
                                onPlay: _launchCurrent,
                              ),
                            ],
                          ),
                  ),
                  const BigPictureBottomBar(),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
