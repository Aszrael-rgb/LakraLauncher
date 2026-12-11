import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Barra inferior de la biblioteca.
abstract final class FooterStyle {
  static Color get background => LakraColors.bg;
  static Color get shadow => LakraColors.bgDeep.withValues(alpha: 0.7);
  static Color get line => LakraColors.line;
  static Color get text => LakraColors.fgDim;
  static Color get ticker => LakraColors.fg.withValues(alpha: 0.25);
  static Color get error => LakraColors.fg;
}
