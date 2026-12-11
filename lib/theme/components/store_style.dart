import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// La tienda de la esquina.
abstract final class StoreStyle {
  // Cinta de precaución bajo la cabecera
  static Color get awningStripe => LakraColors.accent;
  static Color get awningStripeAlt => LakraColors.onFg;
  static Color get awningLine => LakraColors.onFg;

  // Título
  static Color get signText => LakraColors.fg;
  static Color get tagline => LakraColors.fgDim;

  // Botones y búsqueda
  static Color get backButton => LakraColors.fg;
  static Color get sourceButton => LakraColors.surfaceLift;
  static Color get sourceButtonSelected => LakraColors.accent;
  static Color get searchInk => LakraColors.fg; // texto e icono
  static Color get searchLine => LakraColors.line;
  static Color get searchHint => LakraColors.fgDim;
  static Color get searchCursor => LakraColors.fg;

  // Fichas
  static Color get cardPaper => LakraColors.surface;
  static Color get cardBorder => LakraColors.line;
  static Color get cardImageBackground => LakraColors.surfaceLift;
  static Color get cardTitle => LakraColors.fg;
  static Color get cardTag => LakraColors.accentInk;

  // Avisos
  static Color get loadingSticker => LakraColors.accent;
  static Color get spinner => LakraColors.accent;
  static Color get messageIcon => LakraColors.accentInk;
  static Color get messageTitle => LakraColors.fg;
  static Color get messageDetail => LakraColors.fgDim;
  static Color get retryButton => LakraColors.accent;
}
