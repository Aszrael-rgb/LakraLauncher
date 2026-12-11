import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Filas de la vista de lista.
abstract final class TicketStyle {
  static Color get paper => LakraColors.surface;
  static Color get paperLit => LakraColors.surfaceLift;
  static Color get line => LakraColors.line;
  static Color get title => LakraColors.fg;
  static Color get thumbBorder => LakraColors.line;
  static Color get thumbIcon => LakraColors.fg;
  static Color get subtitle => LakraColors.fgDim;
  static Color get favoriteOn => LakraColors.accentInk;
  static Color get favoriteOff => LakraColors.fgDim;
}
