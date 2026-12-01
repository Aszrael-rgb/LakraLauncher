import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

/// Atajos globales para mostrar u ocultar el launcher: Alt+Espacio y
/// Alt+Mayús+Espacio (por si otra aplicación ocupa el primero).
List<HotKey> launcherHotKeys() => [
  for (final shift in [false, true])
    HotKey(
      key: PhysicalKeyboardKey.space,
      modifiers: [HotKeyModifier.alt, if (shift) HotKeyModifier.shift],
      scope: HotKeyScope.system,
    ),
];
