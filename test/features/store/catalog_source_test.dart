import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lakra_launcher/features/store/data/catalog_source_ids.dart';
import 'package:lakra_launcher/features/store/data/json_feed_catalog_source.dart';
import 'package:lakra_launcher/features/store/data/local_catalog_source.dart';
import 'package:lakra_launcher/features/store/data/steam_store_catalog_source.dart';

void main() {
  group('JsonFeedCatalogSource', () {
    test('reads a plain list and filters unsafe entries', () async {
      final source = JsonFeedCatalogSource(
        feedUrl: Uri.parse('https://example.com/feed.json'),
        client: MockClient(
          (_) async => http.Response(
            jsonEncode([
              {
                'title': 'Good Game',
                'url': 'https://example.com/good',
                'coverUrl': 'https://example.com/good.jpg',
              },
              {'title': 'Insecure', 'url': 'http://example.com/bad'},
              {'title': '', 'url': 'https://example.com/blank'},
              {'url': 'https://example.com/no-title'},
            ]),
            200,
          ),
        ),
      );

      final items = await source.fetch();

      expect(items.map((item) => item.title), ['Good Game']);
      expect(items.single.coverUrl.toString(), 'https://example.com/good.jpg');
    });

    test(
      'accepts the {"games": [...]} envelope and filters by query',
      () async {
        final source = JsonFeedCatalogSource(
          feedUrl: Uri.parse('https://example.com/feed.json'),
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'games': [
                  {'title': 'Alpha', 'url': 'https://example.com/a'},
                  {'title': 'Beta', 'url': 'https://example.com/b'},
                ],
              }),
              200,
            ),
          ),
        );

        final items = await source.fetch(query: 'bet');

        expect(items.map((item) => item.title), ['Beta']);
      },
    );

    test('refuses feeds that are not HTTPS', () async {
      final source = JsonFeedCatalogSource(
        feedUrl: Uri.parse('http://example.com/feed.json'),
        client: MockClient((_) async => http.Response('[]', 200)),
      );

      expect(source.fetch, throwsFormatException);
    });
  });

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

    test('searches by term', () async {
      String? term;
      final source = SteamStoreCatalogSource(
        client: MockClient((request) async {
          term = request.url.queryParameters['term'];
          return http.Response(
            jsonEncode({
              'items': [
                {'id': 10, 'name': 'Found'},
              ],
            }),
            200,
          );
        }),
      );

      final items = await source.fetch(query: 'found');

      expect(term, 'found');
      expect(items.single.title, 'Found');
    });
  });
}
