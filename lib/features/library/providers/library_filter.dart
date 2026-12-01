import 'package:lakra_launcher/features/library/models/game.dart';

/// Filtra y ordena la biblioteca: favoritos primero y, si hay búsqueda, por
/// parecido con el texto.
List<Game> filterGames(
  List<Game> items, {
  required String query,
  required String selectedTag,
  required bool favoritesOnly,
}) {
  query = query.trim().toLowerCase();
  selectedTag = selectedTag.trim();

  var filtered = favoritesOnly
      ? items.where((game) => game.isFavorite).toList()
      : items;
  if (selectedTag.isNotEmpty && selectedTag.toLowerCase() != 'all') {
    final normalizedTag = selectedTag.toLowerCase();
    filtered = filtered.where((game) {
      final tags = game.tags.map((tag) => tag.toLowerCase());
      return tags.any(
        (tag) => tag == normalizedTag || tag.contains(normalizedTag),
      );
    }).toList();
  }

  if (query.isEmpty) {
    return [...filtered]..sort((left, right) {
      if (left.isFavorite == right.isFavorite) return 0;
      return left.isFavorite ? -1 : 1;
    });
  }

  final matches =
      filtered
          .map(
            (game) => (
              game,
              [game.displayName, ...game.tags]
                  .map((text) => _matchScore(text, query))
                  .reduce((a, b) => a < b ? a : b),
            ),
          )
          .where((entry) => entry.$2 < 1.0)
          .toList()
        ..sort((left, right) {
          if (left.$1.isFavorite != right.$1.isFavorite) {
            return left.$1.isFavorite ? -1 : 1;
          }
          return left.$2.compareTo(right.$2);
        });
  return matches.map((entry) => entry.$1).toList();
}

double _matchScore(String name, String query) {
  final normalized = name.toLowerCase();
  if (normalized == query) return 0;
  if (normalized.startsWith(query)) return 0.1;
  if (normalized.contains(query)) return 0.2;

  // Se compara por runas (no por unidades UTF-16): con emoji o caracteres
  // fuera del BMP, query.length no coincide con el número de runas.
  var queryIndex = 0;
  final queryRunes = query.runes.toList();
  for (final character in normalized.runes) {
    if (character == queryRunes[queryIndex]) {
      queryIndex++;
      if (queryIndex == queryRunes.length) return 0.6;
    }
  }
  return 1.0;
}
