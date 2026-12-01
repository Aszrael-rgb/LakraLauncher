import 'dart:ui';

import 'package:lakra_launcher/theme/accent_colors.dart';

enum GameViewMode { grid, list }

/// Ajustes elegidos por el usuario.
class LauncherSettings {
  const LauncherSettings({
    this.accentIndex = 0,
    this.backgroundPath,
    this.viewMode = GameViewMode.grid,
    this.fullScreen = false,
    this.reduceMotion = false,
  });

  static const defaults = LauncherSettings();

  final int accentIndex;
  final String? backgroundPath;
  final GameViewMode viewMode;
  final bool fullScreen;
  final bool reduceMotion;

  Color get accentColor => launcherAccentOptions[accentIndex].color;

  LauncherSettings copyWith({
    int? accentIndex,
    String? backgroundPath,
    bool clearBackground = false,
    GameViewMode? viewMode,
    bool? fullScreen,
    bool? reduceMotion,
  }) {
    return LauncherSettings(
      accentIndex: accentIndex ?? this.accentIndex,
      backgroundPath: clearBackground
          ? null
          : backgroundPath ?? this.backgroundPath,
      viewMode: viewMode ?? this.viewMode,
      fullScreen: fullScreen ?? this.fullScreen,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}
