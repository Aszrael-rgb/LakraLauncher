import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Indicaciones de botones del mando y teclas.
abstract final class ButtonPromptStyle {
  static const buttonA = Color(0xFF3FA34D);
  static const buttonB = LakraColors.red;
  static const buttonX = Color(0xFF2F6FD6);
  static const buttonY = LakraColors.yellow;
  static const otherButton = LakraColors.white;

  static const glyphOnLight = LakraColors.ink;
  static const glyphOnDark = LakraColors.white;

  /// Borde y texto según el fondo en el que se dibujan.
  static const onDarkSurface = LakraColors.white;
  static const onLightSurface = LakraColors.ink;
  static const shadow = Color(0x55000000);

  // Teclas del teclado (ALT, SPACE…)
  static const keyBackground = LakraColors.white;
  static const keyInk = LakraColors.ink;
}
