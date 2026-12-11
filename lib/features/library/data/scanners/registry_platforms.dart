import 'package:lakra_launcher/features/library/data/scanners/registry_scanner.dart';
import 'package:lakra_launcher/features/library/models/game_platform.dart';

/// Claves del registro donde cada plataforma anota sus juegos. EA tiene su
/// propio escáner (`EaScanner`), con más fuentes que el registro.
const registryScanners = [
  RegistryScanner(GamePlatform.gog, [
    r'HKLM\SOFTWARE\GOG.com\Games',
    r'HKLM\SOFTWARE\WOW6432Node\GOG.com\Games',
  ]),
  RegistryScanner(GamePlatform.battleNet, [
    r'HKLM\SOFTWARE\Blizzard Entertainment',
    r'HKLM\SOFTWARE\WOW6432Node\Blizzard Entertainment',
  ]),
  RegistryScanner(GamePlatform.rockstar, [
    r'HKLM\SOFTWARE\Rockstar Games',
    r'HKLM\SOFTWARE\WOW6432Node\Rockstar Games',
  ]),
];
