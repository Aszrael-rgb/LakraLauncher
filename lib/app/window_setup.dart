import 'dart:async';

import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/config/app_config.dart';
import 'package:lakra_launcher/theme/components/home_style.dart';

/// Prepara la ventana tipo popup: sin barra de título y, si se abrió con
/// Windows, sin llegar a mostrarse.
Future<void> setUpWindow() async {
  await windowManager.ensureInitialized();
  await hotKeyManager.unregisterAll();

  final options = WindowOptions(
    size: AppConfig.windowSize,
    minimumSize: AppConfig.minimumWindowSize,
    center: true,
    backgroundColor: HomeStyle.background,
    alwaysOnTop: true,
    title: AppConfig.name,
    titleBarStyle: TitleBarStyle.hidden,
  );
  unawaited(
    windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setBackgroundColor(HomeStyle.background);
      await windowManager.setPreventClose(true);
      // Con el inicio de Windows la ventana no se muestra en ningún momento.
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
      if (!LaunchOptions.startHidden) {
        await windowManager.show();
        await windowManager.focus();
      }
    }),
  );
}
