import 'package:flutter/material.dart';

enum GameViewMode { grid, list }

class AccentOption {
  const AccentOption(this.name, this.color);

  final String name;
  final Color color;
}

const launcherAccentOptions = <AccentOption>[
  AccentOption('Verde Nuclear', Color.fromARGB(255, 0, 196, 13)),
  AccentOption('8M', Color.fromARGB(255, 107, 0, 184)),
  AccentOption('Rojo Puton', Color.fromARGB(255, 255, 0, 0)),
  AccentOption('Pastas Sonrientes', Color.fromARGB(255, 0, 255, 242)),
  AccentOption('Peppa', Color.fromARGB(255, 255, 88, 202)),
  AccentOption('Doritos Blue', Color.fromARGB(255, 42, 67, 255)),
  AccentOption('Polvito Magico', Color.fromARGB(255, 255, 255, 255)),
];

class LauncherSettings {
  const LauncherSettings({
    this.accentIndex = 0,
    this.backgroundPath,
    this.viewMode = GameViewMode.grid,
    this.launchAtStartup = true,
    this.fullScreen = false,
    this.playIntroVideo = true,
    this.customIntroVideoPath,
    this.reduceMotion = false,
  });

  static const defaults = LauncherSettings();

  final int accentIndex;
  final String? backgroundPath;
  final GameViewMode viewMode;
  final bool launchAtStartup;
  final bool fullScreen;
  final bool playIntroVideo;
  final String? customIntroVideoPath;
  final bool reduceMotion;

  Color get accentColor => launcherAccentOptions[accentIndex].color;

  LauncherSettings copyWith({
    int? accentIndex,
    String? backgroundPath,
    bool clearBackground = false,
    GameViewMode? viewMode,
    bool? launchAtStartup,
    bool? fullScreen,
    bool? playIntroVideo,
    String? customIntroVideoPath,
    bool clearCustomIntroVideo = false,
    bool? reduceMotion,
  }) {
    return LauncherSettings(
      accentIndex: accentIndex ?? this.accentIndex,
      backgroundPath: clearBackground
          ? null
          : backgroundPath ?? this.backgroundPath,
      viewMode: viewMode ?? this.viewMode,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      fullScreen: fullScreen ?? this.fullScreen,
      playIntroVideo: playIntroVideo ?? this.playIntroVideo,
      customIntroVideoPath: clearCustomIntroVideo
          ? null
          : customIntroVideoPath ?? this.customIntroVideoPath,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}
