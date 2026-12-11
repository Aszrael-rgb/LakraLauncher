import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:lakra_launcher/config/app_config.dart';
import 'package:lakra_launcher/theme/palette.dart';

/// La mascota que asoma por la esquina del launcher. La pinta el runner
/// nativo en una ventana aparte (`windows/runner/mascot_overlay.cpp`); desde
/// aquí solo se elige cuál y cuándo se ve.
abstract final class MascotWindow {
  static const _channel = MethodChannel(AppConfig.mascotChannel);

  static String? _folder;
  static bool? _visible;

  /// Muestra la mascota de [color].
  static Future<void> show(LauncherColor color) async {
    if (_folder == color.mascotFolder) return;
    _folder = color.mascotFolder;
    await _call('setMascot', color.mascotFolder);
  }

  /// La oculta (intro, Big Picture) o la vuelve a mostrar.
  static Future<void> setVisible(bool visible) async {
    if (_visible == visible) return;
    _visible = visible;
    await _call('setMascotVisible', visible);
  }

  static Future<void> _call(String method, Object argument) async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod<void>(method, argument);
    } catch (error) {
      debugPrint('No se pudo actualizar la mascota ($method): $error');
    }
  }
}
