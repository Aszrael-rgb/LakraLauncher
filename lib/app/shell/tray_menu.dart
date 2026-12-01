import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';

import 'package:lakra_launcher/config/app_config.dart';

/// Icono junto al reloj y su menú.
class TrayMenu {
  static const showKey = 'show';
  static const exitKey = 'exit';

  static Future<void> setUp() async {
    try {
      await trayManager.setIcon(AppConfig.trayIconPath);
      await trayManager.setToolTip(AppConfig.name);
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: showKey, label: 'Mostrar ${AppConfig.name}'),
            MenuItem.separator(),
            MenuItem(key: exitKey, label: 'Salir'),
          ],
        ),
      );
    } catch (error) {
      debugPrint('No se pudo inicializar el icono de bandeja: $error');
    }
  }
}
