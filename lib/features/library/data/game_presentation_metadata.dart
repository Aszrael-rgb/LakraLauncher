/// Personalización guardada de un juego (nombre, portada, favorito…).
class GamePresentationMetadata {
  const GamePresentationMetadata({
    this.displayName,
    this.coverPath,
    this.coverUrl,
    this.description,
    this.tags = const [],
    this.playTimeSeconds = 0,
    this.isFavorite = false,
    this.steamName,
    this.steamAppId,
  });

  final String? displayName;
  final String? coverPath;
  final String? coverUrl;
  final String? description;
  final List<String> tags;
  final int playTimeSeconds;
  final bool isFavorite;
  final String? steamName;
  final int? steamAppId;

  factory GamePresentationMetadata.fromJson(Map<String, dynamic> json) {
    return GamePresentationMetadata(
      displayName: json['displayName'] as String?,
      coverPath: json['coverPath'] as String?,
      coverUrl: json['coverUrl'] as String?,
      description: json['description'] as String?,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      playTimeSeconds: json['playTimeSeconds'] as int? ?? 0,
      isFavorite: json['isFavorite'] as bool? ?? false,
      steamName: json['steamName'] as String?,
      steamAppId: json['steamAppId'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    'displayName': ?displayName,
    'coverPath': ?coverPath,
    'coverUrl': ?coverUrl,
    'description': ?description,
    if (tags.isNotEmpty) 'tags': tags,
    if (playTimeSeconds != 0) 'playTimeSeconds': playTimeSeconds,
    if (isFavorite) 'isFavorite': true,
    'steamName': ?steamName,
    'steamAppId': ?steamAppId,
  };
}
