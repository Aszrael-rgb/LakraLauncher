import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Pared de ladrillo del fondo (`WallPainter`).
abstract final class WallStyle {
  static const mortar = Color(0xFF15120C); // juntas y desconchones

  // Tonos de los ladrillos
  static const brickDark = Color(0xFF1F1B0D);
  static const brickLight = Color(0xFF38331A);
  static const redBrickDark = Color(0xFF2E1D12);
  static const redBrickLight = Color(0xFF412818);
  static const burntBrick = Color(0xFF17140C);
  static const brickLit = Color(0xFF9E9656); // ladrillo cerca del foco

  // Luz, sombra y desgaste
  static const highlight = LakraColors.white;
  static const shadow = LakraColors.black;
  static const saltpeter = Color(0xFFE9E3CF); // velos de salitre
  static const posterScraps = Color(0xFFE6DDC4); // carteles arrancados
  static const spotlight = Color(0xFFD9D06A); // luz del foco
  static const spotlightEdge = Color(0xFFC8C25A);
}
