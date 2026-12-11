import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/app/shell/global_hotkeys.dart';
import 'package:lakra_launcher/app/shell/mascot_window.dart';
import 'package:lakra_launcher/app/shell/tray_menu.dart';
import 'package:lakra_launcher/config/app_config.dart';
import 'package:lakra_launcher/features/home/home_page.dart';
import 'package:lakra_launcher/features/intro/intro_video_overlay.dart';
import 'package:lakra_launcher/features/home/providers/launcher_mode_provider.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/ambient/ambient_state.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/theme/app_theme.dart';
import 'package:lakra_launcher/theme/palette.dart';

/// La aplicación y su comportamiento como popup de escritorio: bandeja, atajo
/// global, mando y ocultar en lugar de cerrar.
class LakraLauncherApp extends ConsumerStatefulWidget {
  const LakraLauncherApp({super.key});

  @override
  ConsumerState<LakraLauncherApp> createState() => _LakraLauncherAppState();
}

class _LakraLauncherAppState extends ConsumerState<LakraLauncherApp>
    with WindowListener, TrayListener {
  final _homeKey = GlobalKey<LakraHomePageState>();
  final _hotkeys = GlobalHotkeys();
  static const _gamepadChannel = MethodChannel(AppConfig.gamepadChannel);

  /// La intro solo se ve al abrir Lakra, no al arrancar oculto con Windows
  /// ni cada vez que se vuelve a mostrar el popup.
  bool _showIntro = !LaunchOptions.startHidden;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    trayManager.addListener(this);
    _gamepadChannel.setMethodCallHandler((call) async {
      if (call.method == 'showLauncher') await _showLauncher();
      if (call.method == 'gamepadInput' && call.arguments is String) {
        GamepadInput.dispatch(call.arguments as String);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeShell());
  }

  Future<void> _initializeShell() async {
    if (!LaunchOptions.startHidden) unawaited(_showLauncher());
    await TrayMenu.setUp();
    await _hotkeys.register(() => unawaited(_toggleLauncher()));
  }

  /// El atajo abre el popup y, si ya está delante, lo vuelve a ocultar.
  Future<void> _toggleLauncher() async {
    if (await windowManager.isVisible() && await windowManager.isFocused()) {
      // Si se oculta a mitad de la intro, se corta: no sigue reproduciéndose oculta.
      if (_showIntro && mounted) setState(() => _showIntro = false);
      _setActive(false);
      await windowManager.hide();
    } else {
      final settings = await ref.read(launcherSettingsProvider.future);
      if (settings.introOnHotkey && !_showIntro && mounted) {
        setState(() => _showIntro = true);
      }
      await _showLauncher();
    }
  }

  /// Trae el popup al frente (atajo, bandeja o mando) donde se dejó.
  Future<void> _showLauncher() async {
    final settings = await ref.read(launcherSettingsProvider.future);
    final bigPicture =
        ref.read(launcherModeProvider) == LauncherMode.bigPicture;
    if (settings.fullScreen || bigPicture) {
      await windowManager.setFullScreen(true);
    }
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
    _setActive(true);
    // Con la intro delante el foco es suyo (Esc para saltarla).
    if (!_showIntro) _homeKey.currentState?.focusSearch();
  }

  // El movimiento ambiental solo corre con la ventana a la vista y con foco.
  @override
  void onWindowFocus() {
    _homeKey.currentState?.onLauncherFocused();
    _setActive(true);
  }

  @override
  void onWindowBlur() => _setActive(false);

  @override
  void onWindowMinimize() => _setActive(false);

  @override
  void onWindowRestore() => _setActive(true);

  void _setActive(bool active) {
    if (mounted) ref.read(windowActiveProvider.notifier).state = active;
  }

  /// Los colores no son constantes: al cambiar de modo se reconstruye todo el
  /// árbol (sin perder su estado) para que cada widget lea la paleta nueva.
  void _rebuildAll() {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  @override
  // Alt+F4 solo oculta el popup; se sale desde el menú de la bandeja.
  void onWindowClose() {
    _setActive(false);
    unawaited(windowManager.hide());
  }

  @override
  void onTrayIconMouseDown() => unawaited(_showLauncher());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == TrayMenu.showKey) unawaited(_showLauncher());
    if (menuItem.key == TrayMenu.exitKey) unawaited(windowManager.destroy());
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    _gamepadChannel.setMethodCallHandler(null);
    _hotkeys.unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(themeColorProvider, (_, color) {
      LakraColors.tint = color;
      _rebuildAll();
    });
    LakraColors.tint = ref.watch(themeColorProvider);
    // La mascota asoma junto a la ventana salvo con la intro o en Big Picture.
    final bigPicture =
        ref.watch(launcherModeProvider) == LauncherMode.bigPicture;
    final mascot = LauncherColor.from(LakraColors.tint);
    final mascotVisible = !_showIntro && !bigPicture;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MascotWindow.show(mascot);
      MascotWindow.setVisible(mascotVisible);
    });
    return MaterialApp(
      title: AppConfig.name,
      debugShowCheckedModeBanner: false,
      theme: buildLakraTheme(),
      home: Stack(
        fit: StackFit.expand,
        children: [
          LakraHomePage(key: _homeKey),
          if (_showIntro)
            IntroVideoOverlay(
              onFinished: () {
                if (!mounted) return;
                setState(() => _showIntro = false);
                _homeKey.currentState?.focusSearch();
              },
            ),
        ],
      ),
    );
  }
}
