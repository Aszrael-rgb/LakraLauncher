import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Persiana de la derecha con el juego enfocado.
abstract final class FeaturedDoorStyle {
  // Marco
  static const frame = Color(0xFF8E8A55);
  static const background = Color(0xFF2D2E18);
  static const shadows = [
    BoxShadow(color: Color(0xB3000000), blurRadius: 6, offset: Offset(-3, 6)),
    BoxShadow(
      color: Color(0xCC000000),
      blurRadius: 42,
      offset: Offset(-16, 30),
    ),
  ];

  // Foco
  static const lamp = Color(0xFFE9E6D2);
  static const lampGlow = Color(0xAAF3EDB1);

  // Lamas
  static const shutterGradient = [
    Color(0xFF8B8A4C),
    Color(0xFF4A4A28),
    Color(0xFF1F2010),
  ];
  static const slatLine = LakraColors.night;
  static const slatShine = LakraColors.white;
  static const grit = LakraColors.black;
  static const light = Color(0xFFF3EDB1);

  // Contenido
  static const title = LakraColors.cream;
  static const titleOutline = LakraColors.night;
  static const platform = LakraColors.orange;
  static const platformShadow = LakraColors.black;
  static const description = LakraColors.white;
  static const posterPaper = LakraColors.white;
  static const posterBorder = LakraColors.ink;
  static const posterIcon = LakraColors.white;

  // Botones
  static const favoriteOn = LakraColors.yellow;
  static const favoriteOff = LakraColors.white;
  static const detailsButton = LakraColors.white;
}
