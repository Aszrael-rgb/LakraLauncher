import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Panel de la derecha con el juego enfocado ("foco").
abstract final class SpotlightStyle {
  static Color get background => LakraColors.surface;
  static Color get border => LakraColors.accent;

  // Degradados que funden la portada con el panel
  static Color get fade => LakraColors.bg;
  static Color get fadeClear => LakraColors.bg.withValues(alpha: 0);

  // Texto
  static Color get title => LakraColors.fg;
  static Color get meta => LakraColors.fgDim;
  static Color get description => LakraColors.fg.withValues(alpha: 0.9);
  static Color get platform => LakraColors.accentInk;

  // Botones
  static Color get playFill => LakraColors.accent;
  static Color get playHover =>
      Color.lerp(LakraColors.accent, LakraColors.white, 0.25)!;
  static Color get playText => LakraColors.onAccent;
  static Color get ghostBorder => LakraColors.accent.withValues(alpha: 0.6);
  static Color get ghostHoverFill => LakraColors.accent;
  static Color get ghostHoverText => LakraColors.onAccent;
  static Color get favoriteOn => LakraColors.accentInk;
  static Color get favoriteOff => LakraColors.fg;
}
