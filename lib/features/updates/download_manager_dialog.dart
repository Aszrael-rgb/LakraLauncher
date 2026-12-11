import 'dart:async';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lakra_launcher/features/store/data/corner_catalog_backend.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';

/// Gestor de actualizaciones: comprueba si hay versión nueva, la descarga con
/// su progreso y, al terminar, la instala sola y reabre el launcher.
///
/// Con [autoStart] la descarga empieza sin pulsar nada (el usuario ya aceptó
/// actualizar en el aviso).
Future<void> showDownloadManager(
  BuildContext context,
  LauncherUpdateService service, {
  bool autoStart = false,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DownloadManager(service: service, autoStart: autoStart),
  );
}

enum _Stage { checking, upToDate, available, downloading, installing, failed }

class _DownloadManager extends StatefulWidget {
  const _DownloadManager({required this.service, required this.autoStart});
  final LauncherUpdateService service;
  final bool autoStart;
  @override
  State<_DownloadManager> createState() => _DownloadManagerState();
}

class _DownloadManagerState extends State<_DownloadManager> {
  _Stage _stage = _Stage.checking;
  LauncherRelease? _release;
  String? _error;
  int _received = 0;
  int? _total;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    // Si ya se sabe que hay una versión nueva, no hace falta preguntar otra vez.
    final known = widget.service.available.value;
    try {
      _release = known ?? await widget.service.checkForUpdate();
    } catch (error) {
      _error = '$error';
    }
    if (!mounted) return;
    setState(() {
      _stage = _error != null
          ? _Stage.failed
          : _release == null
          ? _Stage.upToDate
          : _Stage.available;
    });
    if (_stage == _Stage.available && widget.autoStart) unawaited(_update());
  }

  Future<void> _update() async {
    final release = _release;
    if (release == null) return;
    setState(() {
      _stage = _Stage.downloading;
      _error = null;
      _received = 0;
      _total = null;
    });
    try {
      final file = await widget.service.downloadUpdate(
        release,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      setState(() => _stage = _Stage.installing);
      await widget.service.scheduleInstall(file);
      // El backend dejaría bloqueados sus archivos durante la actualización.
      await CornerCatalogBackend.instance.stop();
      await windowManager.destroy();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.failed;
        _error = '$error';
      });
    }
  }

  String get _progressLabel {
    final mb = _received / (1024 * 1024);
    final total = _total;
    if (total == null) return '${mb.toStringAsFixed(1)} MB';
    return '${mb.toStringAsFixed(1)} de '
        '${(total / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _content() {
    final release = _release;
    switch (_stage) {
      case _Stage.checking:
        return const Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 14),
            Text('Buscando versiones disponibles…'),
          ],
        );
      case _Stage.upToDate:
        return const Text('Tienes la versión más reciente.');
      case _Stage.failed:
        return Text('No se pudo completar la actualización.\n\n$_error');
      case _Stage.available:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lakra Launcher ${release!.version}'),
            const SizedBox(height: 8),
            if (release.notes.isNotEmpty) ...[
              Text(release.notes),
              const SizedBox(height: 12),
            ],
            const Text(
              'Al pulsar Actualizar se descarga, se verifica y se instala '
              'sola. El launcher se cerrará un momento y se volverá a abrir.',
            ),
          ],
        );
      case _Stage.downloading:
        final total = _total;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Descargando Lakra Launcher ${release!.version}…'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == null || total == 0 ? null : _received / total,
            ),
            const SizedBox(height: 8),
            Text(_progressLabel),
          ],
        );
      case _Stage.installing:
        return const Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 14),
            Flexible(
              child: Text('Instalando… el launcher se reabrirá en un momento.'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _stage == _Stage.downloading || _stage == _Stage.installing;
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.system_update_alt_rounded),
          SizedBox(width: 10),
          Text('Actualizaciones'),
        ],
      ),
      content: SizedBox(width: 420, child: _content()),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        if (_stage == _Stage.available ||
            (_stage == _Stage.failed && _release != null))
          FilledButton.icon(
            onPressed: _update,
            icon: const Icon(Icons.system_update_alt_rounded),
            label: Text(_stage == _Stage.failed ? 'Reintentar' : 'Actualizar'),
          ),
      ],
    );
  }
}
