import 'package:lakra_launcher/features/library/data/scanners/registry_scanner.dart';
import 'package:lakra_launcher/features/library/models/game_platform.dart';

/// Claves del registro donde cada plataforma anota sus juegos.
const registryScanners = [
  RegistryScanner(GamePlatform.ea, [
    r'HKLM\SOFTWARE\EA Games',
    r'HKLM\SOFTWARE\WOW6432Node\EA Games',
    r'HKLM\SOFTWARE\Origin Games',
    r'HKLM\SOFTWARE\WOW6432Node\Origin Games',
  ]),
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
