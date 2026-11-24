import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'models/launcher_settings.dart';
import 'providers/launcher_settings_provider.dart';
import 'providers/mode_provider.dart';
import 'theme/lakra_colors.dart';
import 'services/gamepad_input.dart';
import 'services/intro_video_preloader.dart';
import 'services/launch_options.dart';
import 'widgets/lakra_home_page.dart';

class LakraLauncherApp extends ConsumerStatefulWidget {
  const LakraLauncherApp({super.key});

  @override
  ConsumerState<LakraLauncherApp> createState() => _LakraLauncherAppState();
}

class _LakraLauncherAppState extends ConsumerState<LakraLauncherApp>
    with WindowListener, TrayListener {
  final _homeKey = GlobalKey<LakraHomePageState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  HotKey? _registeredHotKey;
  static const _gamepadChannel = MethodChannel('lakra_launcher/gamepad');

  HotKey _hotKey({required bool fallback}) => HotKey(
    key: PhysicalKeyboardKey.space,
    modifiers: [HotKeyModifier.alt, if (fallback) HotKeyModifier.shift],
    scope: HotKeyScope.system,
  );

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
    if (!LaunchOptions.startMinimized) unawaited(_showLauncher());
    try {
      await trayManager.setIcon('windows/runner/resources/app_icon.ico');
      await trayManager.setToolTip('Lakra Launcher');
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: 'show', label: 'Mostrar Lakra Launcher'),
            MenuItem.separator(),
            MenuItem(key: 'exit', label: 'Salir'),
          ],
        ),
      );
    } catch (error) {
      debugPrint('No se pudo inicializar el icono de bandeja: $error');
    }

    final primary = _hotKey(fallback: false);
    try {
      await hotKeyManager.register(
        primary,
        keyDownHandler: (_) => unawaited(_showLauncher()),
      );
      _registeredHotKey = primary;
    } catch (error) {
      debugPrint(
        'Alt+Espacio no está disponible; intentando alternativa: $error',
      );
      final fallback = _hotKey(fallback: true);
      try {
        await hotKeyManager.register(
          fallback,
          keyDownHandler: (_) => unawaited(_showLauncher()),
        );
        _registeredHotKey = fallback;
      } catch (fallbackError) {
        debugPrint('No se pudo registrar el atajo alternativo: $fallbackError');
      }
    }
  }

  bool _introShown = false;

  /// Trae la ventana al frente (atajo, bandeja o mando). No la recentra: la
  /// deja donde el usuario la puso, como cualquier programa.
  Future<void> _showLauncher() async {
    final settings = await ref.read(launcherSettingsProvider.future);
    if (settings.playIntroVideo && !_introShown) {
      _introShown = true;
      try {
        await IntroVideoPreloader.instance.warmUp(
          customVideoPath: settings.customIntroVideoPath,
        );
      } catch (error) {
        debugPrint('No se pudo preparar el vídeo de introducción: $error');
      }
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      _homeKey.currentState?.showIntroVideo();
    }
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
  // Como cualquier programa, la ventana no se oculta al perder el foco.
  void onWindowBlur() {}

  @override
  // La X cierra el programa, como en cualquier aplicación de Windows.
  void onWindowClose() => unawaited(windowManager.destroy());

  @override
  void onTrayIconMouseDown() => unawaited(_showLauncher());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'show') unawaited(_showLauncher());
    if (menuItem.key == 'exit') unawaited(windowManager.destroy());
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    _gamepadChannel.setMethodCallHandler(null);
    final hotKey = _registeredHotKey;
    if (hotKey != null) unawaited(hotKeyManager.unregister(hotKey));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(launcherSettingsProvider, (previous, next) {
      next.whenData((settings) {
        final previousSettings = previous?.valueOrNull;
        if (settings.playIntroVideo &&
            (previousSettings == null ||
                !previousSettings.playIntroVideo ||
                previousSettings.customIntroVideoPath !=
                    settings.customIntroVideoPath)) {
          unawaited(_warmIntroVideo(settings.customIntroVideoPath));
        }
      });
    });

    final settings =
        ref.watch(launcherSettingsProvider).valueOrNull ??
        LauncherSettings.defaults;

    return MaterialApp(
      title: 'Lakra Launcher',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: _paperTheme(settings.accentColor),

      home: LakraHomePage(key: _homeKey),
    );
  }

  Future<void> _warmIntroVideo(String? customVideoPath) async {
    try {
      await IntroVideoPreloader.instance.warmUp(
        customVideoPath: customVideoPath,
      );
    } catch (error) {
      debugPrint('No se pudo precargar el vídeo de introducción: $error');
    }
  }
}

/// Tema claro "papel y calle": diálogos de papel con borde de tinta, botones
/// planos con sombra dura y tipografía de cartel en los títulos.
ThemeData _paperTheme(Color accent) {
  const ink = LakraColors.ink;
  final base =
      ColorScheme.fromSeed(
        seedColor: LakraColors.red,
        brightness: Brightness.light,
        surface: LakraColors.paper,
      ).copyWith(
        primary: ink,
        onPrimary: Colors.white,
        secondary: LakraColors.red,
        onSurface: ink,
        outline: ink,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: base,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Segoe UI',
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: LakraColors.red,
      selectionColor: Color(0x55FFD100),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: LakraColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: ink, width: 2.5),
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      titleTextStyle: const TextStyle(
        fontFamily: LakraFonts.poster,
        fontSize: 24,
        color: ink,
        letterSpacing: 1,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        textStyle: const TextStyle(
          fontFamily: LakraFonts.poster,
          letterSpacing: 1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ink),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: ink, width: 1.6),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: ink),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: ink, width: 1.6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: ink, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: LakraColors.red, width: 2.2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: LakraColors.yellow,
      side: const BorderSide(color: ink, width: 1.4),
      labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w700),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(2),
      ),
      textStyle: const TextStyle(
        fontFamily: LakraFonts.label,
        color: Colors.white,
        fontSize: LakraText.caption,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      selectedColor: LakraColors.red,
      iconColor: ink,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(ink),
    ),
  );
}
