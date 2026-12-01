import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';

const _games = [
  Game(
    id: 'a',
    name: 'Alpha Quest',
    platform: GamePlatform.custom,
    launchTarget: r'C:\a.exe',
    tags: ['RPG'],
    isFavorite: true,
  ),
  Game(
    id: 'b',
    name: 'Beta Racer',
    platform: GamePlatform.custom,
    launchTarget: r'C:\b.exe',
    tags: ['Racing'],
  ),
  Game(
    id: 'c',
    name: 'Gamma RPG Tales',
    platform: GamePlatform.custom,
    launchTarget: r'C:\c.exe',
    tags: ['RPG'],
  ),
];

Future<List<Game>> _filtered({
  String query = '',
  String tag = 'All',
  bool favoritesOnly = false,
}) async {
  final container = ProviderContainer(
    overrides: [presentedGamesProvider.overrideWith((ref) async => _games)],
  );
  addTearDown(container.dispose);
  container.read(searchQueryProvider.notifier).state = query;
  container.read(selectedTagProvider.notifier).state = tag;
  container.read(favoritesOnlyProvider.notifier).state = favoritesOnly;
  await container.read(presentedGamesProvider.future);
  return container.read(filteredGamesProvider).requireValue;
}

void main() {
  test('favorites-only still applies when a tag is selected', () async {
    final result = await _filtered(tag: 'RPG', favoritesOnly: true);
    expect(result.map((game) => game.id), ['a']);
  });

  test('tag filter alone keeps every game with that tag', () async {
    final result = await _filtered(tag: 'RPG');
    expect(result.map((game) => game.id), ['a', 'c']);
  });

  test('search with characters outside the BMP does not throw', () async {
    final result = await _filtered(query: '🎮 zz');
    expect(result, isEmpty);
  });
}
