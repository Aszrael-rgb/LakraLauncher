import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lakra_launcher/features/settings/data/launcher_settings_store.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/services/windows_startup_service.dart';
import 'package:lakra_launcher/theme/palette.dart';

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

/// Carga los ajustes y aplica los cambios.
class LauncherSettingsNotifier extends AsyncNotifier<LauncherSettings> {
  @override
  Future<LauncherSettings> build() async {
    final settings = await ref.watch(launcherSettingsStoreProvider).load();
    LakraColors.tint = settings.themeColor;
    await _removeDeprecatedMetadataCredentials();
    // Sin esperar: registrar el arranque no debe retrasar la apertura.
    unawaited(ref.watch(windowsStartupServiceProvider).register());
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

  Future<void> setThemeColor(Color color) async {
    await _save((settings) => settings.copyWith(themeColor: color));
  }

  Future<void> setViewMode(GameViewMode viewMode) async {
    await _save((settings) => settings.copyWith(viewMode: viewMode));
  }

  Future<void> setReduceMotion(bool enabled) async {
    await _save((settings) => settings.copyWith(reduceMotion: enabled));
  }

  Future<void> setIntroOnHotkey(bool enabled) async {
    await _save((settings) => settings.copyWith(introOnHotkey: enabled));
  }

  Future<void> setFullScreen(bool enabled) async {
    await _save((settings) => settings.copyWith(fullScreen: enabled));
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
    LakraColors.tint = settings.themeColor;
    await ref.read(launcherSettingsStoreProvider).save(settings);
    state = AsyncData(settings);
  }
}

/// `true` cuando el usuario pidió reducir las animaciones.
final reduceMotionProvider = Provider<bool>(
  (ref) =>
      ref.watch(launcherSettingsProvider).valueOrNull?.reduceMotion ?? false,
);

/// Color general elegido para el launcher.
final themeColorProvider = Provider<Color>(
  (ref) =>
      ref.watch(launcherSettingsProvider).valueOrNull?.themeColor ??
      LakraColors.defaultTint,
);
