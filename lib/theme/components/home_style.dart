import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Fondo de la ventana principal y carteles de carga.
abstract final class HomeStyle {
  /// También es el color de la ventana antes de que cargue la interfaz.
  static Color get background => LakraColors.bg;
  static Color get skeletonFill => LakraColors.surfaceLift;
  static Color get skeletonBorder => LakraColors.line;
}
