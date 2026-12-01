import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lakra_launcher/features/store/data/catalog_source.dart';
import 'package:lakra_launcher/features/store/data/https_uri.dart';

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
    final response = await _client.get(feedUrl).timeout(catalogTimeout);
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
    final url = parseHttpsUri(raw['url']);
    if (title is! String || title.trim().isEmpty || url == null) return null;
    final id = raw['id'];
    return CatalogItem(
      id: id is String && id.isNotEmpty ? id : url.toString(),
      title: title.trim(),
      url: url,
      coverUrl: parseHttpsUri(raw['coverUrl']),
    );
  }

  @override
  void close() => _client.close();
}
