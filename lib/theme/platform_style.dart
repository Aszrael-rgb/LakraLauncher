import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game_platform.dart';

/// Color e icono de cada plataforma de juegos.
extension GamePlatformStyle on GamePlatform {
  Color get color => switch (this) {
    GamePlatform.steam => const Color(0xFF2A475E),
    GamePlatform.epic => const Color(0xFF5B4B9A),
    GamePlatform.ea => const Color(0xFFD03A2F),
    GamePlatform.gog => const Color(0xFF8E2F8A),
    GamePlatform.battleNet => const Color(0xFF1B6FC2),
    GamePlatform.rockstar => const Color(0xFFB8860B),
    GamePlatform.custom => const Color(0xFF8A4B14),
    GamePlatform.emulator => const Color(0xFF14776A),
  };

  IconData get icon => switch (this) {
    GamePlatform.steam => Icons.circle,
    GamePlatform.epic => Icons.diamond_outlined,
    GamePlatform.ea => Icons.sports_esports_outlined,
    GamePlatform.gog => Icons.gamepad_outlined,
    GamePlatform.battleNet => Icons.ac_unit_rounded,
    GamePlatform.rockstar => Icons.star_outline_rounded,
    GamePlatform.custom => Icons.folder_open_rounded,
    GamePlatform.emulator => Icons.gamepad_rounded,
  };
}
