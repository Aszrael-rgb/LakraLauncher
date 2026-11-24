import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Entrada de catálogo: solo metadatos públicos, sin enlaces de descarga.
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.title,
    required this.url,
    this.coverUrl,
    this.subtitle,
  });

  final String id;
  final String title;
  final Uri url;
  final Uri? coverUrl;
  final String? subtitle;
}

/// Origen de un catálogo de juegos. Cambiar de origen es cambiar de
/// implementación o de URL; la interfaz no depende de ningún sitio concreto.
abstract class CatalogSource {
  String get name;
  Future<List<CatalogItem>> fetch({String query = ''});
  void close() {}
}

const _timeout = Duration(seconds: 45);

const steamCatalogSourceId = '2d6c7f2c-7be1-4a65-9a5d-6c4a3e56c5a1';
const gogCatalogSourceId = '9f3e1d88-0af4-4a5f-a51c-0a6cd52f0f11';
const steamRipCatalogSourceId = 'c1e726dc-a1c9-4f83-b81e-3d1f04f8d131';
const steamUnlockedCatalogSourceId = '45b31b49-11dd-4b7d-b3b7-659d295e5aa8';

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
          .timeout(_timeout);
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

class LocalCatalogSource implements CatalogSource {
  LocalCatalogSource({
    required this.sourceId,
    required this.label,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String sourceId;
  final String label;
  final http.Client _client;

  @override
  String get name => label;

  @override
  Future<List<CatalogItem>> fetch({String query = ''}) async {
    final started = await CornerCatalogBackend.instance.ensureStarted(
      client: _client,
    );
    if (!started) {
      throw http.ClientException('El catálogo local no está disponible.');
    }
    final uri = CornerCatalogBackend.instance.baseUri
        .resolve('/catalog/$sourceId')
        .replace(
          queryParameters: {
            if (query.trim().isNotEmpty) 'query': query.trim(),
            'limit': '120',
          },
        );
    final response = await _client
        .get(
          uri,
          headers: {
            'Authorization': 'Bearer ${CornerCatalogBackend.instance.token}',
          },
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'El catálogo local respondió HTTP ${response.statusCode}',
        uri,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final list = decoded is Map ? decoded['games'] : null;
    if (list is! List) {
      throw const FormatException(
        'El catálogo local no tiene el formato esperado.',
      );
    }
    final items = <CatalogItem>[];
    for (final raw in list.whereType<Map<dynamic, dynamic>>()) {
      final title = raw['title'];
      final url = _httpsUri(raw['url']);
      if (title is! String || title.trim().isEmpty || url == null) continue;
      final id = raw['id'];
      items.add(
        CatalogItem(
          id: id is String && id.isNotEmpty ? id : url.toString(),
          title: title.trim(),
          url: url,
          coverUrl: _httpsUri(raw['coverUrl']),
        ),
      );
    }
    return items;
  }

  Uri? _httpsUri(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  @override
  void close() => _client.close();
}

class BackendCatalogSource extends LocalCatalogSource {
  BackendCatalogSource({
    required super.sourceId,
    required super.label,
    super.client,
  });
}

/// Catálogo público de la tienda de Steam (ofertas, novedades y búsqueda).
class SteamStoreCatalogSource implements CatalogSource {
  SteamStoreCatalogSource({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  String get name => 'Steam';

  @override
  Future<List<CatalogItem>> fetch({String query = ''}) async {
    final term = query.trim();
    if (term.isEmpty) return _featured();

    final uri = Uri.https('store.steampowered.com', '/api/storesearch/', {
      'term': term,
      'l': 'spanish',
      'cc': 'ES',
    });
    final json = await _getJson(uri);
    final items = json is Map ? json['items'] : null;
    if (items is! List) return const [];
    return [
      for (final item in items.whereType<Map<dynamic, dynamic>>())
        ?_fromSearch(item),
    ];
  }

  Future<List<CatalogItem>> _featured() async {
    final uri = Uri.https(
      'store.steampowered.com',
      '/api/featuredcategories/',
      {'l': 'spanish', 'cc': 'ES'},
    );
    final json = await _getJson(uri);
    if (json is! Map) return const [];

    final seen = <int>{};
    final result = <CatalogItem>[];
    for (final key in const ['top_sellers', 'specials', 'new_releases']) {
      final section = json[key];
      final items = section is Map ? section['items'] : null;
      if (items is! List) continue;
      for (final item in items.whereType<Map<dynamic, dynamic>>()) {
        final id = item['id'];
        final title = item['name'];
        if (id is! int || title is! String || !seen.add(id)) continue;
        result.add(
          CatalogItem(
            id: 'steam:$id',
            title: title,
            url: Uri.https('store.steampowered.com', '/app/$id/'),
            coverUrl: _header(id),
            subtitle: _sectionLabel(key),
          ),
        );
      }
    }
    return result;
  }

  CatalogItem? _fromSearch(Map<dynamic, dynamic> item) {
    final id = item['id'];
    final title = item['name'];
    if (id is! int || title is! String) return null;
    return CatalogItem(
      id: 'steam:$id',
      title: title,
      url: Uri.https('store.steampowered.com', '/app/$id/'),
      coverUrl: _header(id),
    );
  }

  Uri _header(int id) =>
      Uri.https('cdn.akamai.steamstatic.com', '/steam/apps/$id/header.jpg');

  String _sectionLabel(String key) => switch (key) {
    'top_sellers' => 'Más vendidos',
    'specials' => 'Ofertas',
    _ => 'Novedades',
  };

  Future<Object?> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Steam respondió HTTP ${response.statusCode}',
        uri,
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  @override
  void close() => _client.close();
}

/// Feed JSON HTTPS genérico: una lista, o `{"games": [...]}`, con elementos
/// `{id?, title, url, coverUrl?}`. Es el mismo formato que valida el backend
/// local, de modo que para usar otro catálogo basta con cambiar la URL.
class JsonFeedCatalogSource implements CatalogSource {
  JsonFeedCatalogSource({
    required this.feedUrl,
    this.label = 'Feed JSON',
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri feedUrl;
  final String label;
  final http.Client _client;

  static const maxItems = 120;

  @override
  String get name => label;

  @override
  Future<List<CatalogItem>> fetch({String query = ''}) async {
    if (feedUrl.scheme != 'https' || feedUrl.userInfo.isNotEmpty) {
      throw const FormatException(
        'El feed debe usar HTTPS y no puede incluir credenciales.',
      );
    }
    final response = await _client.get(feedUrl).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'El feed respondió HTTP ${response.statusCode}',
        feedUrl,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final list = decoded is List
        ? decoded
        : decoded is Map
        ? decoded['games']
        : null;
    if (list is! List) {
      throw const FormatException('El feed no tiene el formato esperado.');
    }

    final needle = query.trim().toLowerCase();
    final items = <CatalogItem>[];
    for (final raw in list.whereType<Map<dynamic, dynamic>>()) {
      final item = _parse(raw);
      if (item == null) continue;
      if (needle.isNotEmpty && !item.title.toLowerCase().contains(needle)) {
        continue;
      }
      items.add(item);
      if (items.length >= maxItems) break;
    }
    return items;
  }

  CatalogItem? _parse(Map<dynamic, dynamic> raw) {
    final title = raw['title'];
    final url = _httpsUri(raw['url']);
    if (title is! String || title.trim().isEmpty || url == null) return null;
    final id = raw['id'];
    return CatalogItem(
      id: id is String && id.isNotEmpty ? id : url.toString(),
      title: title.trim(),
      url: url,
      coverUrl: _httpsUri(raw['coverUrl']),
    );
  }

  Uri? _httpsUri(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  @override
  void close() => _client.close();
}
