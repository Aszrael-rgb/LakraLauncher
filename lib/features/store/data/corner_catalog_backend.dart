import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'package:lakra_launcher/features/store/data/catalog_source.dart';

/// Arranca y detiene el servicio local de catálogos (`backend/`).
class CornerCatalogBackend {
  CornerCatalogBackend._();

  static final instance = CornerCatalogBackend._();

  Process? _process;
  String? _token;
  int _port = 18765;
  bool _starting = false;

  Uri get baseUri => Uri.parse('http://127.0.0.1:$_port');

  String get token => _token ?? '';

  Future<bool> ensureStarted({http.Client? client}) async {
    if (!Platform.isWindows) return false;
    if (_starting) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (await _isHealthy(client: client)) return true;
    if (_starting) return false;

    _starting = true;
    try {
      _token = _generateToken();
      _port = await _findAvailablePort();
      final executable = await _findExecutable();
      if (executable != null) {
        _process = await Process.start(
          executable.path,
          const [],
          environment: _environment(),
          workingDirectory: executable.parent.path,
          mode: ProcessStartMode.normal,
        );
      } else {
        final backendDirectory = Directory(
          '${Directory.current.path}${Platform.pathSeparator}backend',
        );
        if (!await backendDirectory.exists()) return false;
        _process = await Process.start(
          'python',
          [
            '-m',
            'uvicorn',
            'app.main:app',
            '--host',
            '127.0.0.1',
            '--port',
            '$_port',
            '--log-level',
            'warning',
            '--workers',
            '1',
          ],
          environment: _environment(),
          workingDirectory: backendDirectory.path,
          mode: ProcessStartMode.normal,
        );
      }

      for (var attempt = 0; attempt < 30; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (await _isHealthy(client: client)) return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      _starting = false;
    }
  }

  Map<String, String> _environment() {
    final environment = <String, String>{
      'CORNER_API_TOKEN': token,
      'CORNER_API_PORT': '$_port',
      'CORNER_APP_DATA_DIR': _appDataDirectory(),
    };
    return environment;
  }

  String _appDataDirectory() {
    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      return '$localAppData${Platform.pathSeparator}LakraLauncher';
    }
    return Directory.current.path;
  }

  String _generateToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  Future<bool> _isHealthy({http.Client? client}) async {
    if (_token == null) return false;
    final probe = client ?? http.Client();
    try {
      final response = await probe
          .get(
            baseUri.resolve('/health'),
            headers: {'Authorization': 'Bearer $_token'},
          )
          .timeout(catalogTimeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    } finally {
      if (client == null) probe.close();
    }
  }

  Future<File?> _findExecutable() async {
    final applicationDirectory = File(Platform.resolvedExecutable).parent.path;
    final candidates = <String>[
      '$applicationDirectory'
          '${Platform.pathSeparator}corner-catalog-api.exe',
      '$applicationDirectory'
          '${Platform.pathSeparator}backend'
          '${Platform.pathSeparator}corner-catalog-api.exe',
      '${Directory.current.path}${Platform.pathSeparator}backend'
          '${Platform.pathSeparator}dist'
          '${Platform.pathSeparator}corner-catalog-api.exe',
    ];
    for (final path in candidates) {
      final file = File(path);
      if (await file.exists()) return file;
    }
    return null;
  }

  Future<int> _findAvailablePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  void close() {
    _process?.kill(ProcessSignal.sigterm);
    _process = null;
    _token = null;
  }

  Future<void> stop() async {
    final process = _process;
    _process = null;
    _token = null;
    if (process == null) return;
    if (Platform.isWindows) {
      try {
        await Process.run('taskkill', [
          '/PID',
          '${process.pid}',
          '/T',
          '/F',
        ]).timeout(const Duration(seconds: 8));
      } catch (_) {
        process.kill(ProcessSignal.sigterm);
      }
    } else {
      process.kill(ProcessSignal.sigterm);
    }
  }
}
