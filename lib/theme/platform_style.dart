import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game_platform.dart';
import 'package:lakra_launcher/theme/palette.dart';

/// Color e icono de cada plataforma de juegos.
extension GamePlatformStyle on GamePlatform {
  /// Cada plataforma tiene su tono de gris (de oscuro a claro), no un color.
  Color get color => Color.lerp(
    LakraColors.fgDim,
    LakraColors.fg,
    (index + 1) / (GamePlatform.values.length + 1),
  )!;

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
