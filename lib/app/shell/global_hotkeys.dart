import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

import 'package:lakra_launcher/config/hotkeys.dart';

/// Registro de los atajos globales de [launcherHotKeys].
class GlobalHotkeys {
  final _registered = <HotKey>[];

  Future<void> register(VoidCallback onPressed) async {
    for (final hotKey in launcherHotKeys()) {
      try {
        await hotKeyManager.register(
          hotKey,
          keyDownHandler: (_) => onPressed(),
        );
        _registered.add(hotKey);
      } catch (error) {
        debugPrint('No se pudo registrar el atajo global: $error');
      }
    }
  }

  void unregister() {
    for (final hotKey in _registered) {
      unawaited(hotKeyManager.unregister(hotKey));
    }
  }
}
