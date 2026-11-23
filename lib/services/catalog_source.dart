import 'dart:async';
import 'dart:convert';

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

const _timeout = Duration(seconds: 15);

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
