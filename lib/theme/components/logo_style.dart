import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Colores del nombre "LAKRA LAUNCHER" y de la secuencia de arranque.
abstract final class LogoStyle {
  static Color get bone => LakraColors.fg;
  static Color get signal => LakraColors.accentInk;
  static Color get dim => LakraColors.fgDim;
  static Color get ground => LakraColors.bg;
}
