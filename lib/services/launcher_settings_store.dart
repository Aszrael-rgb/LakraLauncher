import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/launcher_settings.dart';

class LauncherSettingsStore {
  static const _accentKey = 'settings_accent_index';
  static const _backgroundKey = 'settings_background_path';
  static const _viewModeKey = 'settings_view_mode';
  static const _startupKey = 'settings_launch_at_startup';
  static const _fullScreenKey = 'settings_full_screen';
  static const _playIntroVideoKey = 'settings_play_intro_video';
  static const _customIntroVideoKey = 'settings_custom_intro_video_path';
  static const _urbanThemeKey = 'settings_urban_theme';
  static const _reduceMotionKey = 'settings_reduce_motion';
  static const _supportedBackgroundExtensions = {'png', 'jpg', 'jpeg', 'webp'};
  static const _supportedVideoExtensions = {'mp4', 'mkv', 'avi', 'mov', 'webm'};

  Future<LauncherSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    if (!preferences.containsKey(_startupKey)) {
      await preferences.setBool(_startupKey, true);
    }
    if (!preferences.containsKey(_playIntroVideoKey)) {
      await preferences.setBool(_playIntroVideoKey, true);
    }

    final storedAccent = preferences.getInt(_accentKey) ?? 0;
    final accentIndex =
        storedAccent >= 0 && storedAccent < launcherAccentOptions.length
        ? storedAccent
        : 0;
    final storedView = preferences.getString(_viewModeKey);
    final backgroundPath = preferences.getString(_backgroundKey);
    final customIntroPath = preferences.getString(_customIntroVideoKey);

    final storedUrban = preferences.getString(_urbanThemeKey);
    final urbanTheme = UrbanTheme.values.firstWhere(
      (theme) => theme.name == storedUrban,
      orElse: () => UrbanTheme.both,
    );

    return LauncherSettings(
      urbanTheme: urbanTheme,
      reduceMotion: preferences.getBool(_reduceMotionKey) ?? false,
      accentIndex: accentIndex,
      backgroundPath:
          backgroundPath != null && await File(backgroundPath).exists()
          ? backgroundPath
          : null,
      viewMode: storedView == GameViewMode.list.name
          ? GameViewMode.list
          : GameViewMode.grid,
      launchAtStartup: preferences.getBool(_startupKey) ?? true,
      fullScreen: preferences.getBool(_fullScreenKey) ?? false,
      playIntroVideo: preferences.getBool(_playIntroVideoKey) ?? true,
      customIntroVideoPath:
          customIntroPath != null && await File(customIntroPath).exists()
          ? customIntroPath
          : null,
    );
  }

  Future<void> save(LauncherSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_accentKey, settings.accentIndex);
    await preferences.setString(_viewModeKey, settings.viewMode.name);
    await preferences.setBool(_startupKey, settings.launchAtStartup);
    await preferences.setBool(_fullScreenKey, settings.fullScreen);
    await preferences.setBool(_playIntroVideoKey, settings.playIntroVideo);
    await preferences.setString(_urbanThemeKey, settings.urbanTheme.name);
    await preferences.setBool(_reduceMotionKey, settings.reduceMotion);
    if (settings.backgroundPath == null) {
      await preferences.remove(_backgroundKey);
    } else {
      await preferences.setString(_backgroundKey, settings.backgroundPath!);
    }
    if (settings.customIntroVideoPath == null) {
      await preferences.remove(_customIntroVideoKey);
    } else {
      await preferences.setString(
        _customIntroVideoKey,
        settings.customIntroVideoPath!,
      );
    }
  }

  Future<String> importBackground(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('No existe la imagen seleccionada', sourcePath);
    }

    final extension = sourcePath.split('.').last.toLowerCase();
    if (!_supportedBackgroundExtensions.contains(extension)) {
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

  Future<String> importIntroVideo(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('No existe el vídeo seleccionado', sourcePath);
    }

    final extension = sourcePath.split('.').last.toLowerCase();
    if (!_supportedVideoExtensions.contains(extension)) {
      throw const FormatException('Formato de vídeo no compatible');
    }

    final supportDirectory = await getApplicationSupportDirectory();
    final videoDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}intro_videos',
    );
    await videoDirectory.create(recursive: true);
    final destination = File(
      '${videoDirectory.path}${Platform.pathSeparator}lakra_intro.$extension',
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
