import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/updates/download_manager_dialog.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';

/// Busca una versión nueva. Si la hay, marca el gestor de actualizaciones y,
/// la primera vez en esta sesión, ofrece instalarla.
Future<void> checkForAppUpdate(
  BuildContext context,
  LauncherUpdateService service,
) async {
  try {
    final release = await service.checkForUpdate();
    if (release == null || !context.mounted) return;
    if (service.promptedVersion == release.version) return;
    service.promptedVersion = release.version;
    final install = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Lakra Launcher ${release.version} disponible'),
        content: Text(
          release.notes.isEmpty
              ? 'Hay una versión nueva. ¿Quieres actualizar ahora? Se '
                    'descargará e instalará sola, y el launcher se volverá a '
                    'abrir.'
              : 'Hay una versión nueva. ¿Quieres actualizar ahora? Se '
                    'descargará e instalará sola, y el launcher se volverá a '
                    'abrir.\n\n${release.notes}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Más tarde'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.system_update_alt_rounded),
            label: const Text('Actualizar'),
          ),
        ],
      ),
    );
    if (install == true && context.mounted) {
      await showDownloadManager(context, service, autoStart: true);
    }
  } catch (error) {
    debugPrint('No se pudo comprobar si hay actualizaciones: $error');
  }
}
