import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Aviso que aparece cuando no hay nada que mostrar.
abstract final class EmptyStateStyle {
  static Color get icon => LakraColors.accentInk;
  static Color get title => LakraColors.fg;
  static Color get detail => LakraColors.fgDim;
}
