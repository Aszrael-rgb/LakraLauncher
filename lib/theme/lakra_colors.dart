import 'package:flutter/material.dart';

import '../models/game.dart';

/// Paleta "papel y calle": pared de cemento, papel de cartel, tinta y los
/// colores de las banderas de Colombia y Venezuela como protagonistas.
abstract final class LakraColors {
  static const wall = Color(0xFFC9C3B6); // cemento
  static const paper = Color(0xFFEFE8D6); // papel de cartel
  static const paperShade = Color(0xFFD9D0B9);
  static const ink = Color(0xFF1B1916);
  static const inkSoft = Color(0xFF55504A);
  static const tape = Color(0xFFE9D56B);
  static const red = Color(0xFFCE1126);
  static const yellow = Color(0xFFFFD100);
  static const blue = Color(0xFF0033A0);
  static const error = Color(0xFFB3261E);

  // Alias usados por varias pantallas.
  static const text = ink;
  static const muted = inkSoft;
  static const subtle = Color(0xFF7A746B);
}

/// Familias tipográficas del sistema (Windows) para el look de calle.
abstract final class LakraFonts {
  static const poster = 'Impact'; // titulares de cartel
  static const marker = 'Ink Free'; // notas a mano
  static const label = 'Courier New'; // cinta de rotuladora
}

/// Tamaños mínimos pensados para leerse a distancia (mando/TV).
abstract final class LakraText {
  static const micro = 11.0;
  static const caption = 12.0;
  static const body = 14.0;
}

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
