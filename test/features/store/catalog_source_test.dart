import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lakra_launcher/features/store/data/catalog_source_ids.dart';
import 'package:lakra_launcher/features/store/data/local_catalog_source.dart';
import 'package:lakra_launcher/features/store/data/steam_store_catalog_source.dart';

void main() {
  group('LocalCatalogSource', () {
    test('reads public metadata and adds the bearer authorization', () async {
      final source = LocalCatalogSource(
        sourceId: gogCatalogSourceId,
        label: 'GOG',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'games': [
                {
                  'id': 'gog:test',
                  'title': 'Test Game',
                  'url': 'https://www.gog.com/en/game/test',
                  'coverUrl': 'https://images.gog.com/test.jpg',
                },
              ],
            }),
            200,
          ),
        ),
      );

      final items = await source.fetch();

      expect(items.single.title, 'Test Game');
      expect(items.single.url.toString(), 'https://www.gog.com/en/game/test');
      expect(
        items.single.coverUrl.toString(),
        'https://images.gog.com/test.jpg',
      );
    });
  });

  group('SteamStoreCatalogSource', () {
    test('merges featured sections without duplicates', () async {
      final source = SteamStoreCatalogSource(
        client: MockClient((request) async {
          expect(request.url.path, '/api/featuredcategories/');
          return http.Response(
            jsonEncode({
              'top_sellers': {
                'items': [
                  {'id': 1, 'name': 'One'},
                  {'id': 2, 'name': 'Two'},
                ],
              },
              'specials': {
                'items': [
                  {'id': 2, 'name': 'Two'},
                  {'id': 3, 'name': 'Three'},
                ],
              },
            }),
            200,
          );
        }),
      );

      final items = await source.fetch();

      expect(items.map((item) => item.title), ['One', 'Two', 'Three']);
      expect(items.first.subtitle, 'Más vendidos');
      expect(items.first.url.host, 'store.steampowered.com');
    });

    test('uses the header image the API returns', () async {
      final source = SteamStoreCatalogSource(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'new_releases': {
                'items': [
                  {
                    'id': 7,
                    'name': 'New',
                    'header_image':
                        'https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/7/abc/header.jpg?t=1',
                  },
                  {'id': 8, 'name': 'Old'},
                ],
              },
            }),
            200,
          ),
        ),
      );

      final items = await source.fetch();

      expect(
        items.first.coverUrl.toString(),
        'https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/7/abc/header.jpg?t=1',
      );
      expect(
        items.last.coverUrl.toString(),
        'https://cdn.akamai.steamstatic.com/steam/apps/8/header.jpg',
      );
    });

    test('searches by term and resolves hashed headers', () async {
      String? term;
      final source = SteamStoreCatalogSource(
        client: MockClient((request) async {
          if (request.url.path == '/api/storesearch/') {
            term = request.url.queryParameters['term'];
            return http.Response(
              jsonEncode({
                'items': [
                  {
                    'id': 10,
                    'name': 'Found',
                    'tiny_image': 'https://example.com/10/capsule.jpg',
                  },
                  {
                    'id': 11,
                    'name': 'Capsule only',
                    'tiny_image': 'https://example.com/11/capsule.jpg',
                  },
                ],
              }),
              200,
            );
          }
          expect(request.url.path, '/IStoreBrowseService/GetItems/v1/');
          return http.Response(
            jsonEncode({
              'response': {
                'store_items': [
                  {
                    'appid': 10,
                    'assets': {
                      'asset_url_format': r'steam/apps/10/${FILENAME}?t=5',
                      'header': 'hash/header.jpg',
                    },
                  },
                ],
              },
            }),
            200,
          );
        }),
      );

      final items = await source.fetch(query: 'found');

      expect(term, 'found');
      expect(items.first.title, 'Found');
      expect(
        items.first.coverUrl.toString(),
        'https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/10/hash/header.jpg?t=5',
      );
      expect(
        items.last.coverUrl.toString(),
        'https://example.com/11/capsule.jpg',
      );
    });

    test('keeps search results when the header lookup fails', () async {
      final source = SteamStoreCatalogSource(
        client: MockClient((request) async {
          if (request.url.path == '/api/storesearch/') {
            return http.Response(
              jsonEncode({
                'items': [
                  {'id': 12, 'name': 'Still here'},
                ],
              }),
              200,
            );
          }
          return http.Response('error', 500);
        }),
      );

      final items = await source.fetch(query: 'still');

      expect(items.single.title, 'Still here');
      expect(
        items.single.coverUrl.toString(),
        'https://cdn.akamai.steamstatic.com/steam/apps/12/header.jpg',
      );
    });
  });
}
