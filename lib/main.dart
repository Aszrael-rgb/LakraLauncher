import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'desktop_shell.dart';
import 'services/launch_options.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  LaunchOptions.startMinimized = args.contains(LaunchOptions.minimizedFlag);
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
