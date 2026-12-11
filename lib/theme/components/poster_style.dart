import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Portadas del muro (vista de cuadrícula).
abstract final class PosterStyle {
  static Color get card => LakraColors.surface;
  static Color get border => LakraColors.line;
  static Color get title => LakraColors.fg;
  static Color get subtitle => LakraColors.fgDim;

  /// Velo que apaga las portadas no enfocadas (en lugar de pasarlas a gris).
  static Color get dim => LakraColors.black;

  // Etiqueta de plataforma sobre la portada
  static Color get badge => LakraColors.bgDeep.withValues(alpha: 0.8);
  static Color get badgeFade => LakraColors.bgDeep.withValues(alpha: 0);
  static Color get badgeText => LakraColors.accentInk;

  // Botones sobre la portada
  static Color get favoriteOn => LakraColors.accentInk;
  static Color get favoriteOff => LakraColors.fg;
  static Color get toolBackground => LakraColors.bgDeep.withValues(alpha: 0.9);
  static Color get toolForeground => LakraColors.fg;
  static Color get removeHover => LakraColors.fg;

  // Portada sin imagen
  static Color get fallbackLetter => LakraColors.fg;
  static Color get fallbackShadow => LakraColors.onFg;

  /// Sombra de contacto bajo la portada enfocada.
  static Color get glow => LakraColors.black.withValues(alpha: 0.4);
}
