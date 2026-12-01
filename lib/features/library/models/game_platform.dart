/// Plataformas de las que puede venir un juego. Su nombre visible está aquí; su
/// color e icono, en `theme/platform_style.dart`.
enum GamePlatform {
  steam,
  epic,
  ea,
  gog,
  battleNet,
  rockstar,
  custom,
  emulator,
}

extension GamePlatformLabel on GamePlatform {
  String get label => switch (this) {
    GamePlatform.steam => 'Steam',
    GamePlatform.epic => 'Epic Games',
    GamePlatform.ea => 'EA app',
    GamePlatform.gog => 'GOG',
    GamePlatform.battleNet => 'Battle.net',
    GamePlatform.rockstar => 'Rockstar Games',
    GamePlatform.custom => 'Lakra',
    GamePlatform.emulator => 'Emulador',
  };
}
