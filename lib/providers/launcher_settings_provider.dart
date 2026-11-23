import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/launcher_settings.dart';
import '../services/launcher_settings_store.dart';
import '../services/windows_startup_service.dart';

final launcherSettingsStoreProvider = Provider<LauncherSettingsStore>(
  (ref) => LauncherSettingsStore(),
);

final windowsStartupServiceProvider = Provider<WindowsStartupService>(
  (ref) => WindowsStartupService(),
);

final launcherSettingsProvider =
    AsyncNotifierProvider<LauncherSettingsNotifier, LauncherSettings>(
      LauncherSettingsNotifier.new,
    );

class LauncherSettingsNotifier extends AsyncNotifier<LauncherSettings> {
  @override
  Future<LauncherSettings> build() async {
    final settings = await ref.watch(launcherSettingsStoreProvider).load();
    await _removeDeprecatedMetadataCredentials();
    if (Platform.isWindows) {
      try {
        ref
            .watch(windowsStartupServiceProvider)
            .setEnabled(settings.launchAtStartup);
      } catch (error) {
        debugPrint('No se pudo configurar el inicio con Windows: $error');
      }
    }
    return settings;
  }

  Future<void> _removeDeprecatedMetadataCredentials() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await Future.wait([
        preferences.remove('igdb_client_id_v1'),
        preferences.remove('igdb_client_secret_v1'),
        preferences.remove('rawg_api_key_v1'),
      ]);
    } catch (error) {
      debugPrint('No se pudieron borrar claves de metadatos antiguas: $error');
    }
  }

  Future<void> setAccentIndex(int index) async {
    if (index < 0 || index >= launcherAccentOptions.length) return;
    await _save((settings) => settings.copyWith(accentIndex: index));
  }

  Future<void> setViewMode(GameViewMode viewMode) async {
    await _save((settings) => settings.copyWith(viewMode: viewMode));
  }

  Future<void> setLaunchAtStartup(bool enabled) async {
    final settings = await future;
    if (Platform.isWindows) {
      ref.read(windowsStartupServiceProvider).setEnabled(enabled);
    }
    await _persist(settings.copyWith(launchAtStartup: enabled));
  }

  Future<void> setUrbanTheme(UrbanTheme theme) async {
    await _save((settings) => settings.copyWith(urbanTheme: theme));
  }

  Future<void> setReduceMotion(bool enabled) async {
    await _save((settings) => settings.copyWith(reduceMotion: enabled));
  }

  Future<void> setFullScreen(bool enabled) async {
    await _save((settings) => settings.copyWith(fullScreen: enabled));
  }

  Future<void> setPlayIntroVideo(bool enabled) async {
    await _save((settings) => settings.copyWith(playIntroVideo: enabled));
  }

  Future<void> setCustomIntroVideoPath(String path) async {
    await _save((settings) => settings.copyWith(customIntroVideoPath: path));
  }

  Future<void> clearCustomIntroVideoPath() async {
    await _save((settings) => settings.copyWith(clearCustomIntroVideo: true));
  }

  Future<void> setBackgroundImage(String sourcePath) async {
    final settings = await future;
    final store = ref.read(launcherSettingsStoreProvider);
    final path = await store.importBackground(sourcePath);
    await _persist(settings.copyWith(backgroundPath: path));
  }

  Future<void> updateBackgroundImage(String sourcePath) async {
    final oldPath = (await future).backgroundPath;
    await setBackgroundImage(sourcePath);
    if (oldPath != null && oldPath != (await future).backgroundPath) {
      await ref
          .read(launcherSettingsStoreProvider)
          .removeBackgroundFile(oldPath);
    }
  }

  Future<void> clearBackgroundImage() async {
    final settings = await future;
    await _persist(settings.copyWith(clearBackground: true));
    await ref
        .read(launcherSettingsStoreProvider)
        .removeBackgroundFile(settings.backgroundPath);
  }

  Future<void> _save(
    LauncherSettings Function(LauncherSettings settings) update,
  ) async {
    final settings = await future;
    await _persist(update(settings));
  }

  Future<void> _persist(LauncherSettings settings) async {
    await ref.read(launcherSettingsStoreProvider).save(settings);
    state = AsyncData(settings);
  }
}
