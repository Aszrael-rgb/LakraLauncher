import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showDownloadManager(
  BuildContext context,
  LauncherUpdateService service,
) async {
  if (!LaunchOptions.isPortable) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _DownloadManager(service: service),
  );
}

class _DownloadManager extends StatefulWidget {
  const _DownloadManager({required this.service});
  final LauncherUpdateService service;
  @override
  State<_DownloadManager> createState() => _DownloadManagerState();
}

class _DownloadManagerState extends State<_DownloadManager> {
  LauncherRelease? _release;
  String? _error;
  File? _downloaded;
  bool _checking = true;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      _release = await widget.service.checkForUpdate();
    } catch (error) {
      _error = error.toString();
    }
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _download() async {
    final release = _release;
    if (release == null) return;
    setState(() {
      _downloading = true;
      _error = null;
    });
    try {
      _downloaded = await widget.service.downloadPortable(release);
    } catch (error) {
      _error = error.toString();
    }
    if (mounted) setState(() => _downloading = false);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Row(
      children: [
        Icon(Icons.download_for_offline_rounded),
        SizedBox(width: 10),
        Text('Gestor de descargas'),
      ],
    ),
    content: SizedBox(
      width: 420,
      child: _checking
          ? const Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 14),
                Text('Buscando versiones disponibles…'),
              ],
            )
          : _error != null
          ? Text('No se pudo completar la operación.\n\n$_error')
          : _downloaded != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Descarga completada y verificada (SHA-256).'),
                const SizedBox(height: 10),
                SelectableText(_downloaded!.path),
                TextButton.icon(
                  onPressed: () =>
                      launchUrl(Uri.directory(_downloaded!.parent.path)),
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Abrir carpeta'),
                ),
              ],
            )
          : _release == null
          ? const Text('Tienes la versión portable más reciente.')
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LakraLauncher ${_release!.version}'),
                const SizedBox(height: 8),
                Text(
                  _release!.notes.isEmpty
                      ? 'Paquete portable para Windows x64.'
                      : _release!.notes,
                ),
                const SizedBox(height: 12),
                const Text(
                  'El archivo se guardará en Descargas y se verificará antes de aparecer aquí.',
                ),
              ],
            ),
    ),
    actions: [
      TextButton(
        onPressed: _downloading ? null : () => Navigator.pop(context),
        child: const Text('Cerrar'),
      ),
      if (_release != null && _downloaded == null)
        FilledButton.icon(
          onPressed: _downloading ? null : _download,
          icon: _downloading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download),
          label: Text(_downloading ? 'Descargando…' : 'Descargar'),
        ),
    ],
  );
}
