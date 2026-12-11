import 'dart:ui';

/// Datos generales de la aplicación: nombre, ventana e integración con Windows.
abstract final class AppConfig {
  static const name = 'Lakra Launcher';

  static const windowSize = Size(1120, 800);
  static const minimumWindowSize = Size(900, 650);

  /// Icono de la bandeja; debe estar declarado como asset en `pubspec.yaml`.
  static const trayIconPath = 'windows/runner/resources/app_icon.ico';

  /// Canal con el runner nativo. El texto debe coincidir con el de
  /// `windows/runner/flutter_window.cpp`.
  static const gamepadChannel = 'lakra_launcher/gamepad';
  static const mascotChannel = 'lakra_launcher/mascot';
}
