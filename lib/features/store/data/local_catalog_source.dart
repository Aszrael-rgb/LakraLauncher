import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lakra_launcher/features/store/data/catalog_source.dart';
import 'package:lakra_launcher/features/store/data/corner_catalog_backend.dart';
import 'package:lakra_launcher/features/store/data/https_uri.dart';

/// Catálogo que sirve el backend local.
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
        .timeout(catalogTimeout);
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
      final url = parseHttpsUri(raw['url']);
      if (title is! String || title.trim().isEmpty || url == null) continue;
      final id = raw['id'];
      items.add(
        CatalogItem(
          id: id is String && id.isNotEmpty ? id : url.toString(),
          title: title.trim(),
          url: url,
          coverUrl: parseHttpsUri(raw['coverUrl']),
        ),
      );
    }
    return items;
  }

  @override
  void close() => _client.close();
}
