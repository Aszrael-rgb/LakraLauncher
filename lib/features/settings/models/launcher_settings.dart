import 'package:flutter/painting.dart';

import 'package:lakra_launcher/theme/palette.dart';

enum GameViewMode { grid, list }

/// Ajustes elegidos por el usuario.
class LauncherSettings {
  const LauncherSettings({
    this.themeColor = LakraColors.defaultTint,
    this.backgroundPath,
    this.viewMode = GameViewMode.grid,
    this.fullScreen = false,
    this.reduceMotion = false,
    this.introOnHotkey = false,
  });

  static const defaults = LauncherSettings();

  /// Color de la mascota elegida (uno de [LauncherColor]): acento de botones,
  /// bordes y selección, y la mascota que asoma por la esquina.
  final Color themeColor;
  final String? backgroundPath;
  final GameViewMode viewMode;
  final bool fullScreen;
  final bool reduceMotion;

  /// Ver la intro cada vez que el atajo global trae el launcher.
  final bool introOnHotkey;

  /// Color de los marcos de selección: el de la mascota.
  Color get accentColor => LakraColors.accent;

  /// La mascota del color elegido.
  LauncherColor get mascot => LauncherColor.from(themeColor);

  LauncherSettings copyWith({
    Color? themeColor,
    String? backgroundPath,
    bool clearBackground = false,
    GameViewMode? viewMode,
    bool? fullScreen,
    bool? reduceMotion,
    bool? introOnHotkey,
  }) {
    return LauncherSettings(
      themeColor: themeColor ?? this.themeColor,
      backgroundPath: clearBackground
          ? null
          : backgroundPath ?? this.backgroundPath,
      viewMode: viewMode ?? this.viewMode,
      fullScreen: fullScreen ?? this.fullScreen,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      introOnHotkey: introOnHotkey ?? this.introOnHotkey,
    );
  }
}
