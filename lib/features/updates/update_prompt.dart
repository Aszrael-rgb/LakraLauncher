import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/features/store/data/corner_catalog_backend.dart';
import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/features/updates/download_manager_dialog.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';

/// Busca una versión nueva y, si la hay, ofrece instalarla.
Future<void> checkForAppUpdate(
  BuildContext context,
  LauncherUpdateService service,
) async {
  try {
    final release = await service.checkForUpdate();
    if (release == null || !context.mounted) return;
    final install = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('LakraLauncher ${release.version} disponible'),
        content: Text(
          release.notes.isEmpty
              ? 'Hay una versión nueva. ¿Quieres descargarla e instalarla ahora?'
              : 'Hay una versión nueva. ¿Quieres descargarla e instalarla ahora?\n\n${release.notes}',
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
      if (LaunchOptions.isPortable) {
        await showDownloadManager(context, service);
        return;
      }
      await _installAppUpdate(context, service, release);
    }
  } catch (error) {
    debugPrint('No se pudo comprobar si hay actualizaciones: $error');
  }
}

Future<void> _installAppUpdate(
  BuildContext context,
  LauncherUpdateService service,
  LauncherRelease release,
) async {
  var loadingDialogOpen = true;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Text('Descargando LakraLauncher ${release.version}…'),
            ),
          ],
        ),
      ),
    ),
  );
  try {
    final installer = await service.downloadInstaller(release);
    await CornerCatalogBackend.instance.stop();
    await Process.start(installer.path, const [
      '/VERYSILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      '/CLOSEAPPLICATIONS',
    ], mode: ProcessStartMode.detached);
    if (context.mounted) Navigator.of(context).pop();
    loadingDialogOpen = false;
    await windowManager.destroy();
  } catch (error) {
    if (loadingDialogOpen && context.mounted) Navigator.of(context).pop();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo instalar la actualización: $error')),
      );
    }
  }
}
