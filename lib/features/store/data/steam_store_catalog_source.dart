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
