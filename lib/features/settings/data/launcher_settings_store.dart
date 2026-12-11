import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/shared/utils/image_files.dart';
import 'package:lakra_launcher/theme/palette.dart';

/// Lee y guarda los ajustes, y copia la imagen de fondo.
class LauncherSettingsStore {
  static const _themeColorKey = 'settings_theme_color';
  static const _backgroundKey = 'settings_background_path';
  static const _viewModeKey = 'settings_view_mode';
  static const _fullScreenKey = 'settings_full_screen';
  static const _reduceMotionKey = 'settings_reduce_motion';
  static const _introOnHotkeyKey = 'settings_intro_on_hotkey';

  Future<LauncherSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedView = preferences.getString(_viewModeKey);
    final backgroundPath = preferences.getString(_backgroundKey);

    return LauncherSettings(
      reduceMotion: preferences.getBool(_reduceMotionKey) ?? false,
      introOnHotkey: preferences.getBool(_introOnHotkeyKey) ?? false,
      themeColor: LakraColors.fromStored(preferences.getInt(_themeColorKey)),
      backgroundPath:
          backgroundPath != null && await File(backgroundPath).exists()
          ? backgroundPath
          : null,
      viewMode: storedView == GameViewMode.list.name
          ? GameViewMode.list
          : GameViewMode.grid,
      fullScreen: preferences.getBool(_fullScreenKey) ?? false,
    );
  }

  Future<void> save(LauncherSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_themeColorKey, settings.themeColor.toARGB32());
    // Ajustes de color retirados: acento antiguo y modo día/noche.
    await preferences.remove('settings_accent_index');
    await preferences.remove('settings_theme_mode');
    await preferences.setString(_viewModeKey, settings.viewMode.name);
    await preferences.setBool(_fullScreenKey, settings.fullScreen);
    // Se borran los ajustes retirados: murales, vídeo de introducción y el
    // interruptor de inicio con Windows (ahora siempre activo).
    await preferences.remove('settings_launch_at_startup');
    await preferences.remove('settings_urban_theme');
    await preferences.remove('settings_play_intro_video');
    await preferences.remove('settings_custom_intro_video_path');
    await preferences.setBool(_reduceMotionKey, settings.reduceMotion);
    await preferences.setBool(_introOnHotkeyKey, settings.introOnHotkey);
    if (settings.backgroundPath == null) {
      await preferences.remove(_backgroundKey);
    } else {
      await preferences.setString(_backgroundKey, settings.backgroundPath!);
    }
  }

  Future<String> importBackground(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('No existe la imagen seleccionada', sourcePath);
    }

    final extension = sourcePath.split('.').last.toLowerCase();
    if (!supportedImageExtensions.contains(extension)) {
      throw const FormatException('Formato de imagen no compatible');
    }

    final supportDirectory = await getApplicationSupportDirectory();
    final backgroundDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}backgrounds',
    );
    await backgroundDirectory.create(recursive: true);
    final destination = File(
      '${backgroundDirectory.path}${Platform.pathSeparator}launcher_background.$extension',
    );
    await source.copy(destination.path);
    return destination.path;
  }

  Future<void> removeBackgroundFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
