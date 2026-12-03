import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lakra_launcher/features/store/data/catalog_source.dart';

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
    final results = [
      for (final item in items.whereType<Map<dynamic, dynamic>>())
        ?_fromSearch(item),
    ];
    return _withHeaders(results);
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
            coverUrl: _imageUrl(item['header_image']) ?? _legacyHeader(id),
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
      coverUrl: _imageUrl(item['tiny_image']) ?? _legacyHeader(id),
    );
  }

  /// La búsqueda solo da una cápsula pequeña. Las cabeceras de los juegos
  /// recientes llevan un hash en la ruta, así que se piden en bloque a
  /// `IStoreBrowseService/GetItems`; si falla, se queda la cápsula.
  Future<List<CatalogItem>> _withHeaders(List<CatalogItem> items) async {
    if (items.isEmpty) return items;
    final Map<int, Uri> headers;
    try {
      headers = await _fetchHeaders([
        for (final item in items) int.parse(item.id.substring(6)),
      ]);
    } catch (_) {
      return items;
    }
    return [
      for (final item in items)
        CatalogItem(
          id: item.id,
          title: item.title,
          url: item.url,
          coverUrl: headers[int.parse(item.id.substring(6))] ?? item.coverUrl,
          subtitle: item.subtitle,
        ),
    ];
  }

  Future<Map<int, Uri>> _fetchHeaders(List<int> appIds) async {
    final uri = Uri.https(
      'api.steampowered.com',
      '/IStoreBrowseService/GetItems/v1/',
      {
        'input_json': jsonEncode({
          'ids': [
            for (final id in appIds) {'appid': id},
          ],
          'context': {'language': 'spanish', 'country_code': 'ES'},
          'data_request': {'include_assets': true},
        }),
      },
    );
    final json = await _getJson(uri);
    final response = json is Map ? json['response'] : null;
    final storeItems = response is Map ? response['store_items'] : null;
    if (storeItems is! List) return const {};
    final result = <int, Uri>{};
    for (final item in storeItems.whereType<Map<dynamic, dynamic>>()) {
      final id = item['appid'] ?? item['id'];
      final assets = item['assets'];
      if (id is! int || assets is! Map) continue;
      final format = assets['asset_url_format'];
      final header = assets['header'];
      if (format is! String || header is! String) continue;
      final url = _imageUrl(
        'https://shared.akamai.steamstatic.com/store_item_assets/'
        '${format.replaceFirst(r'${FILENAME}', header)}',
      );
      if (url != null) result[id] = url;
    }
    return result;
  }

  /// URL de imagen que da la API, solo si es HTTPS.
  Uri? _imageUrl(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  /// Ruta antigua de la cabecera: solo funciona en juegos sin hash.
  Uri _legacyHeader(int id) =>
      Uri.https('cdn.akamai.steamstatic.com', '/steam/apps/$id/header.jpg');

  String _sectionLabel(String key) => switch (key) {
    'top_sellers' => 'Más vendidos',
    'specials' => 'Ofertas',
    _ => 'Novedades',
  };

  Future<Object?> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(catalogTimeout);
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
