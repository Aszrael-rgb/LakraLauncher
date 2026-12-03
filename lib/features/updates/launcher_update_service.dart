import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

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
    required this.installerUrl,
    required this.checksumUrl,
    this.portableUrl,
    this.portableChecksumUrl,
  });

  final String version;
  final String name;
  final String notes;
  final Uri installerUrl;
  final Uri checksumUrl;
  final Uri? portableUrl;
  final Uri? portableChecksumUrl;
}

/// Consulta las releases de GitHub y descarga el instalador.
class LauncherUpdateService {
  LauncherUpdateService({http.Client? client})
    : _client = client ?? http.Client();

  static const _repository = 'Aszrael-rgb/LakraLauncher';
  static const _installerName = 'LakraLauncher-Setup-x64.exe';
  static const _checksumName = 'LakraLauncher-Setup-x64.sha256';
  static const _portableName = 'LakraLauncher-Portable-x64.exe';
  static const _portableChecksumName = 'LakraLauncher-Portable-x64.sha256';

  final http.Client _client;

  Future<LauncherRelease?> checkForUpdate() async {
    if (!Platform.isWindows) return null;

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
    if (installerUrl == null || checksumUrl == null) return null;
    if (installerUrl.scheme != 'https' ||
        checksumUrl.scheme != 'https' ||
        installerUrl.host != 'github.com' ||
        checksumUrl.host != 'github.com' ||
        (portableUrl != null &&
            (portableUrl.scheme != 'https' ||
                portableUrl.host != 'github.com')) ||
        (portableChecksumUrl != null &&
            (portableChecksumUrl.scheme != 'https' ||
                portableChecksumUrl.host != 'github.com'))) {
      return null;
    }

    return LauncherRelease(
      version: version,
      name: title is String && title.isNotEmpty
          ? title
          : 'LakraLauncher $version',
      notes: notes is String
          ? notes.trim().substring(0, notes.trim().length.clamp(0, 600))
          : '',
      installerUrl: installerUrl,
      checksumUrl: checksumUrl,
      portableUrl: portableUrl,
      portableChecksumUrl: portableChecksumUrl,
    );
  }

  Future<File> downloadInstaller(LauncherRelease release) async {
    final directory = await Directory.systemTemp.createTemp('lakra-update-');
    final installer = File(
      '${directory.path}${Platform.pathSeparator}LakraLauncher-Setup-x64.exe',
    );
    try {
      final checksum = await _downloadText(release.checksumUrl);
      final expected = checksum
          .trim()
          .split(RegExp(r'\s+'))
          .first
          .toLowerCase();
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(expected)) {
        throw const FormatException('El checksum de la release no es válido.');
      }

      await _downloadFile(release.installerUrl, installer);
      final actual = await installer.openRead().transform(sha256).first;
      if (actual.toString() != expected) {
        throw const FormatException(
          'La descarga del instalador no superó la verificación.',
        );
      }
      return installer;
    } catch (_) {
      if (await directory.exists()) await directory.delete(recursive: true);
      rethrow;
    }
  }

  Future<File> downloadPortable(LauncherRelease release) async {
    final url = release.portableUrl;
    final checksumUrl = release.portableChecksumUrl;
    if (url == null || checksumUrl == null)
      throw const HttpException(
        'Esta release todavía no incluye el paquete portable.',
      );
    final directory = Directory(
      '${Platform.environment['USERPROFILE']}\\Downloads',
    );
    await directory.create(recursive: true);
    final file = File('${directory.path}\\LakraLauncher-Portable-x64.exe');
    final checksum = (await _downloadText(
      checksumUrl,
    )).trim().split(RegExp(r'\s+')).first.toLowerCase();
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(checksum))
      throw const FormatException('El checksum portable no es válido.');
    try {
      await _downloadFile(url, file);
      final actual = await file.openRead().transform(sha256).first;
      if (actual.toString() != checksum) {
        throw const FormatException(
          'La descarga portable no superó la verificación SHA-256.',
        );
      }
      return file;
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  Future<void> _downloadFile(Uri uri, File file) async {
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
      await response.pipe(file.openWrite()).timeout(const Duration(minutes: 5));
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

  void close() => _client.close();
}
