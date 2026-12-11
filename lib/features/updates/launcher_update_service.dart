import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:lakra_launcher/app/launch_options.dart';

const launcherAppVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '1.0.0',
);

/// Versión publicada que se puede instalar.
class LauncherRelease {
  const LauncherRelease({
    required this.version,
    required this.name,
    required this.notes,
    this.installerUrl,
    this.checksumUrl,
    this.portableUrl,
    this.portableChecksumUrl,
  });

  final String version;
  final String name;
  final String notes;
  final Uri? installerUrl;
  final Uri? checksumUrl;
  final Uri? portableUrl;
  final Uri? portableChecksumUrl;

  bool get hasInstaller => installerUrl != null && checksumUrl != null;
  bool get hasPortable => portableUrl != null && portableChecksumUrl != null;
}

/// Progreso de una descarga: bytes recibidos y total (null si no se conoce).
typedef DownloadProgress = void Function(int received, int? total);

/// Consulta las releases de GitHub, descarga la actualización y la aplica.
class LauncherUpdateService {
  LauncherUpdateService({http.Client? client, bool? portable})
    : _client = client ?? http.Client(),
      _portable = portable ?? LaunchOptions.isPortable;

  static const _repository = 'Aszrael-rgb/LakraLauncher';
  static const _installerName = 'LakraLauncher-Setup-x64.exe';
  static const _checksumName = 'LakraLauncher-Setup-x64.sha256';
  static const _portableName = 'LakraLauncher-Portable-x64.exe';
  static const _portableChecksumName = 'LakraLauncher-Portable-x64.sha256';

  final http.Client _client;
  final bool _portable;

  /// Última versión nueva encontrada (null si no hay). La cabecera la escucha
  /// para marcar el gestor de actualizaciones sin tener que abrirlo.
  final available = ValueNotifier<LauncherRelease?>(null);

  /// Versión por la que ya se preguntó en esta sesión, para no repetir el
  /// aviso en cada comprobación periódica.
  String? promptedVersion;

  Future<LauncherRelease?> checkForUpdate() async {
    if (!Platform.isWindows) return null;
    final release = await _fetchLatest();
    available.value = release;
    return release;
  }

  Future<LauncherRelease?> _fetchLatest() async {
    final response = await _client
        .get(
          Uri.https('api.github.com', '/repos/$_repository/releases/latest'),
          headers: const {
            'Accept': 'application/vnd.github+json',
            'User-Agent': 'LakraLauncher',
          },
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('GitHub respondió HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) return null;
    final tag = decoded['tag_name'];
    final title = decoded['name'];
    final notes = decoded['body'];
    final assets = decoded['assets'];
    if (tag is! String || assets is! List) return null;
    final version = _releaseVersion(tag);
    if (version == null || !_isNewer(version, launcherAppVersion)) return null;

    Uri? installerUrl;
    Uri? checksumUrl;
    Uri? portableUrl;
    Uri? portableChecksumUrl;
    for (final asset in assets.whereType<Map>()) {
      final name = asset['name'];
      final url = asset['browser_download_url'];
      if (name == _installerName && url is String) {
        installerUrl = Uri.tryParse(url);
      } else if (name == _checksumName && url is String) {
        checksumUrl = Uri.tryParse(url);
      } else if (name == _portableName && url is String) {
        portableUrl = Uri.tryParse(url);
      } else if (name == _portableChecksumName && url is String) {
        portableChecksumUrl = Uri.tryParse(url);
      }
    }
    // Solo descargas de GitHub por HTTPS.
    for (final url in [
      installerUrl,
      checksumUrl,
      portableUrl,
      portableChecksumUrl,
    ]) {
      if (url != null && (url.scheme != 'https' || url.host != 'github.com')) {
        return null;
      }
    }
    // Cada edición necesita su propio paquete: la portable se actualiza con
    // la portable y la instalada con el instalador.
    if (_portable && (portableUrl == null || portableChecksumUrl == null)) {
      return null;
    }
    if (!_portable && (installerUrl == null || checksumUrl == null)) {
      return null;
    }

    return LauncherRelease(
      version: version,
      name: title is String && title.isNotEmpty
          ? title
          : 'Lakra Launcher $version',
      notes: notes is String
          ? notes.trim().substring(0, notes.trim().length.clamp(0, 600))
          : '',
      installerUrl: installerUrl,
      checksumUrl: checksumUrl,
      portableUrl: portableUrl,
      portableChecksumUrl: portableChecksumUrl,
    );
  }

  /// Descarga y verifica el paquete de esta edición (portable o instalador)
  /// en una carpeta temporal.
  Future<File> downloadUpdate(
    LauncherRelease release, {
    DownloadProgress? onProgress,
  }) async {
    final url = _portable ? release.portableUrl : release.installerUrl;
    final checksumUrl = _portable
        ? release.portableChecksumUrl
        : release.checksumUrl;
    if (url == null || checksumUrl == null) {
      throw const HttpException(
        'Esta release no incluye el paquete para esta edición.',
      );
    }
    final directory = await Directory.systemTemp.createTemp('lakra-update-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      '${_portable ? _portableName : _installerName}',
    );
    try {
      final expected = (await _downloadText(
        checksumUrl,
      )).trim().split(RegExp(r'\s+')).first.toLowerCase();
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(expected)) {
        throw const FormatException('El checksum de la release no es válido.');
      }
      await _downloadFile(url, file, onProgress);
      final actual = await file.openRead().transform(sha256).first;
      if (actual.toString() != expected) {
        throw const FormatException(
          'La descarga no superó la verificación SHA-256.',
        );
      }
      return file;
    } catch (_) {
      if (await directory.exists()) await directory.delete(recursive: true);
      rethrow;
    }
  }

  /// Deja preparada la instalación de [update] para cuando el launcher se
  /// cierre. Después hay que cerrar la aplicación (ver `update_apply.dart`).
  ///
  /// - Instalada: el instalador en modo silencioso cierra la app, actualiza y
  ///   vuelve a abrirla.
  /// - Portable: un script espera a que termine este proceso, reemplaza el
  ///   .exe portable que abrió el usuario (para que la próxima vez arranque ya
  ///   la versión nueva) y lo ejecuta; el .exe desempaqueta la versión nueva.
  Future<void> scheduleInstall(File update) async {
    if (!_portable) {
      await Process.start(update.path, const [
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/NORESTART',
        '/CLOSEAPPLICATIONS',
      ], mode: ProcessStartMode.detached);
      return;
    }
    final script = File(
      '${update.parent.path}${Platform.pathSeparator}apply-update.ps1',
    );
    await script.writeAsString(portableSwapScript);
    await Process.start('powershell.exe', [
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-WindowStyle',
      'Hidden',
      '-File',
      script.path,
      '-AppPid',
      '$pid',
      '-Source',
      update.path,
      '-Target',
      portableTarget(),
    ], mode: ProcessStartMode.detached);
  }

  /// Dónde dejar el .exe portable nuevo: el que abrió el usuario (lo indica el
  /// propio .exe al arrancar) o, en versiones antiguas que no lo indican,
  /// Descargas, que es donde suele estar.
  static String portableTarget({
    String? launchedFrom,
    Map<String, String>? environment,
  }) {
    final exe = launchedFrom ?? LaunchOptions.portableExePath;
    if (exe != null && exe.toLowerCase().endsWith('.exe')) return exe;
    final env = environment ?? Platform.environment;
    return '${env['USERPROFILE']}\\Downloads\\$_portableName';
  }

  @visibleForTesting
  static const portableSwapScript = r'''
param([int]$AppPid, [string]$Source, [string]$Target)
# Espera a que Lakra Launcher se cierre, reemplaza el .exe portable y lo abre.
$ErrorActionPreference = 'SilentlyContinue'
Wait-Process -Id $AppPid -Timeout 60
Start-Sleep -Milliseconds 800
$run = $Source
try {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Target) | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Target -Force -ErrorAction Stop
    $run = $Target
} catch { }
Start-Process -FilePath $run
if ($run -eq $Target) {
    Start-Sleep -Seconds 3
    Remove-Item -LiteralPath (Split-Path -Parent $Source) -Recurse -Force
}
''';

  Future<void> _downloadFile(
    Uri uri,
    File file, [
    DownloadProgress? onProgress,
  ]) async {
    final client = HttpClient();
    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 30));
      request.headers.set(HttpHeaders.userAgentHeader, 'LakraLauncher');
      final response = await request.close().timeout(
        const Duration(minutes: 3),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'GitHub respondió HTTP ${response.statusCode}',
          uri: uri,
        );
      }
      final total = response.contentLength > 0 ? response.contentLength : null;
      var received = 0;
      final sink = file.openWrite();
      try {
        await response
            .map((chunk) {
              received += chunk.length;
              onProgress?.call(received, total);
              return chunk;
            })
            .pipe(sink)
            .timeout(const Duration(minutes: 10));
      } finally {
        await sink.close();
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _downloadText(Uri uri) async {
    final response = await _client
        .get(uri, headers: const {'User-Agent': 'LakraLauncher'})
        .timeout(const Duration(minutes: 2));
    if (response.statusCode != 200) {
      throw HttpException('No se pudo descargar la suma de verificación.');
    }
    return utf8.decode(response.bodyBytes);
  }

  String? _releaseVersion(String tag) {
    final match = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(tag);
    if (match == null) return null;
    return '${match[1]}.${match[2]}.${match[3]}';
  }

  bool _isNewer(String candidate, String current) {
    final nextParts = candidate.split('.').map(int.parse).toList();
    final currentParts = _releaseVersion(
      current,
    )?.split('.').map(int.parse).toList();
    if (currentParts == null) return false;
    for (var index = 0; index < 3; index++) {
      if (nextParts[index] != currentParts[index]) {
        return nextParts[index] > currentParts[index];
      }
    }
    return false;
  }

  void close() {
    available.dispose();
    _client.close();
  }
}
