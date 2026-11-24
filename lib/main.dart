import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:video_player_win/video_player_win_plugin.dart';
import 'package:window_manager/window_manager.dart';

import 'desktop_shell.dart';
import 'services/intro_video_preloader.dart';
import 'services/launch_options.dart';
import 'services/launcher_settings_store.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  LaunchOptions.startMinimized = args.contains(LaunchOptions.minimizedFlag);
  if (Platform.isWindows) {
    WindowsVideoPlayer.registerWith();
  }
  unawaited(_preloadIntroVideoAtStartup());
  await windowManager.ensureInitialized();
  await hotKeyManager.unregisterAll();

  const options = WindowOptions(
    size: Size(1120, 800),
    minimumSize: Size(900, 650),
    center: true,
    backgroundColor: Color(0xFF14110B),
    alwaysOnTop: false,
    skipTaskbar: false,
    title: 'Lakra Launcher',
    titleBarStyle: TitleBarStyle.hidden,
  );
  unawaited(
    windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setBackgroundColor(const Color(0xFF14110B));
      await windowManager.setPreventClose(true);
      // Se muestra como cualquier programa; si lo abrió el inicio automático
      // de Windows, queda minimizado en la barra de tareas.
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
      await windowManager.show();
      if (LaunchOptions.startMinimized) {
        await windowManager.minimize();
      } else {
        await windowManager.focus();
      }
    }),
  );

  runApp(const ProviderScope(child: LakraLauncherApp()));
}

Future<void> _preloadIntroVideoAtStartup() async {
  try {
    final settings = await LauncherSettingsStore().load();
    if (settings.playIntroVideo) {
      await IntroVideoPreloader.instance.warmUp(
        customVideoPath: settings.customIntroVideoPath,
      );
    }
  } catch (error) {
    debugPrint('No se pudo precargar el vídeo de introducción: $error');
  }
}
