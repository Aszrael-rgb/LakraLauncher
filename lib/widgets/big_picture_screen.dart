import 'dart:io';
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game.dart';
import '../models/launcher_settings.dart';
import '../providers/launcher_settings_provider.dart';
import '../providers/library_providers.dart';
import '../services/gamepad_input.dart';
import '../theme/lakra_colors.dart';
import '../theme/motion.dart';
import 'button_prompts.dart';
import 'gamepad_keyboard.dart';
import 'cover_art.dart';
import 'paper_kit.dart';
import 'urban/urban_backdrop.dart';

/// Modo Big Picture: una galería de carteles a pantalla completa pensada para
/// mando o TV. El juego enfocado se endereza y crece; el resto se inclina.
class BigPictureScreen extends ConsumerStatefulWidget {
  const BigPictureScreen({
    super.key,
    required this.onExit,
    required this.onLaunch,
  });

  final VoidCallback onExit;
  final ValueChanged<Game> onLaunch;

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
    ref.watch(favoritesOnlyProvider);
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
              const CustomPaint(painter: WallPainter()),
              _ghostCover(current),
              UrbanBackdrop(
                theme: settings.urbanTheme,
                accent: accent,
                animate: !settings.reduceMotion,
              ),
              Column(
                children: [
                  _topBar(accent, games.length),
                  Expanded(
                    child: games.isEmpty
                        ? _empty()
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
                                  itemBuilder: (context, i) => _BigPoster(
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
                              _info(current!, compact: compact),
                            ],
                          ),
                  ),
                  _bottomBar(),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// La portada enfocada aparece como un cartel pegado muy desvaído al fondo.
  Widget _ghostCover(Game? game) {
    final Widget image;
    if (game?.coverPath != null) {
      image = Image.file(
        File(game!.coverPath!),
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => const SizedBox.expand(),
      );
    } else if (game?.automaticCoverUrl != null) {
      image = Image.network(
        game!.automaticCoverUrl!,
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => const SizedBox.expand(),
      );
    } else {
      image = const SizedBox.expand();
    }
    return AnimatedSwitcher(
      duration: Motion.slow,
      child: SizedBox.expand(
        key: ValueKey(game?.id),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Opacity(opacity: 0.2, child: image),
        ),
      ),
    );
  }

  Widget _topBar(Color accent, int count) {
    final query = ref.watch(searchQueryProvider);
    final favorites = ref.watch(favoritesOnlyProvider);
    final time =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 22, 36, 0),
      child: Row(
        children: [
          Transform.rotate(
            angle: -0.03,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
              color: LakraColors.ink,
              child: const StencilText(
                'BIG PICTURE',
                size: 24,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  _Pill(label: 'Biblioteca', selected: !favorites),
                  const SizedBox(width: 10),
                  _Pill(label: 'Favoritos', selected: favorites),
                  if (query.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    LabelStrip('“$query” · $count', angle: -0.02),
                  ],
                ],
              ),
            ),
          ),
          Transform.rotate(
            angle: 0.04,
            child: Sticker(
              fill: LakraColors.yellow,
              radius: 3,
              child: Text(
                time,
                style: const TextStyle(
                  fontFamily: LakraFonts.poster,
                  fontSize: 22,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(Game game, {required bool compact}) {
    return AnimatedSwitcher(
      duration: Motion.medium,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.15),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Column(
        key: ValueKey(game.id),
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: StencilText(
              game.displayName.toUpperCase(),
              size: compact ? 28 : 44,
              maxLines: compact ? 1 : 2,
              align: TextAlign.center,
              color: const Color(0xFFF1E9C9),
              outline: const Color(0xFF0E0C08),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabelStrip(
                game.platform.label.toUpperCase(),
                color: game.platform.color,
                size: 13,
              ),
              if (game.tags.isNotEmpty)
                MarkerText(
                  game.tags.take(3).join(' · '),
                  size: 18,
                  color: const Color(0xFFF28C28),
                ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _launchCurrent,
            child: const Sticker(
              fill: LakraColors.red,
              angle: -0.03,
              radius: 6,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow_rounded, size: 32, color: Colors.white),
                  SizedBox(width: 6),
                  StencilText(
                    'JUGAR',
                    size: 30,
                    color: Colors.white,
                    letterSpacing: 3,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => EmptyBoard(
    title: _favoritesOnly ? 'Aún no tienes favoritos' : 'No hay juegos',
  );

  Widget _bottomBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
    color: LakraColors.ink,
    width: double.infinity,
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: ButtonPromptBar(
        large: true,
        onDark: true,
        prompts: [
          ('A', 'Jugar'),
          ('B', 'Salir de Big Picture'),
          ('X', 'Buscar'),
          ('LB/RB', 'Saltar 5'),
          ('↑ ↓', 'Favoritos'),
        ],
      ),
    ),
  );
}

/// Aviso cuando la galería está vacía.
class EmptyBoard extends StatelessWidget {
  const EmptyBoard({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Transform.rotate(
      angle: -0.03,
      child: Sticker(
        fill: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: StencilText(title, size: 28),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.medium,
    curve: Curves.easeOutBack,
    transformAlignment: Alignment.center,
    transform: Matrix4.rotationZ(selected ? -0.04 : 0),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    decoration: BoxDecoration(
      color: selected ? LakraColors.yellow : Colors.transparent,
      border: Border.all(
        color: selected ? LakraColors.ink : const Color(0xFFB9B28A),
        width: 2,
      ),
      boxShadow: selected
          ? const [BoxShadow(color: LakraColors.ink, offset: Offset(3, 3))]
          : null,
    ),
    child: Text(
      label,
      style: TextStyle(
        fontFamily: LakraFonts.poster,
        fontSize: 17,
        letterSpacing: 1,
        color: selected ? LakraColors.ink : const Color(0xFFB9B28A),
      ),
    ),
  );
}

class _BigPoster extends StatelessWidget {
  const _BigPoster({
    required this.game,
    required this.page,
    required this.controller,
    required this.accent,
    required this.width,
    required this.height,
  });

  final Game game;
  final int page;
  final PageController controller;
  final Color accent;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final current =
            controller.hasClients && controller.position.haveDimensions
            ? controller.page ?? controller.initialPage.toDouble()
            : controller.initialPage.toDouble();
        final delta = page - current;
        final distance = delta.abs().clamp(0.0, 2.0);
        final focus = (1 - distance).clamp(0.0, 1.0);
        final scale = 1.1 - 0.28 * distance.clamp(0.0, 1.0);
        // Los vecinos se inclinan hacia fuera; el enfocado queda recto.
        final tilt = delta.clamp(-1.5, 1.5) * 0.09;
        return Center(
          child: Transform.rotate(
            angle: tilt,
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: 0.55 + 0.45 * focus,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.25 + 0.25 * focus,
                            ),
                            blurRadius: 12 + 14 * focus,
                            offset: Offset(4 + 3 * focus, 8 + 6 * focus),
                          ),
                        ],
                      ),
                      child: ClipRect(
                        child: CustomPaint(
                          painter: PaperPainter(
                            seed: game.id,
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: SizedBox(
                              width: width,
                              height: height,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: LakraColors.ink,
                                    width: 1.4,
                                  ),
                                ),
                                child: _art(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -12,
                      left: width / 2 - 30,
                      child: Tape(
                        angle: Jitter('tape:${game.id}').range(-0.2, 0.2),
                      ),
                    ),
                    if (focus > 0.9)
                      Positioned.fill(
                        left: -12,
                        top: -12,
                        right: -12,
                        bottom: -12,
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: MarkerOutline(
                              color: accent == Colors.white
                                  ? LakraColors.red
                                  : accent,
                              seed: 'bp:${game.id}',
                              width: 5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _art() {
    final fallback = ColoredBox(
      color: game.platform.color.withValues(alpha: 0.7),
      child: Center(
        child: Icon(game.platform.icon, size: 56, color: Colors.white),
      ),
    );
    final provider = coverProviderFor(game, cacheWidth: 560);
    if (provider == null) return fallback;
    return CoverArt(image: provider, fallback: fallback);
  }
}
