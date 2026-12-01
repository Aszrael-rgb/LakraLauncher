import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/app/shell/global_hotkeys.dart';
import 'package:lakra_launcher/app/shell/tray_menu.dart';
import 'package:lakra_launcher/config/app_config.dart';
import 'package:lakra_launcher/features/home/home_page.dart';
import 'package:lakra_launcher/features/home/providers/launcher_mode_provider.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/theme/app_theme.dart';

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
      await windowManager.hide();
    } else {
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
    _homeKey.currentState?.focusSearch();
  }

  @override
  // Alt+F4 solo oculta el popup; se sale desde el menú de la bandeja.
  void onWindowClose() => unawaited(windowManager.hide());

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
    return MaterialApp(
      title: AppConfig.name,
      debugShowCheckedModeBanner: false,
      theme: buildLakraTheme(),
      home: LakraHomePage(key: _homeKey),
    );
  }
}
