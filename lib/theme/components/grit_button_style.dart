import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Botones redondos de la cabecera (`GritButton`).
abstract final class GritButtonStyle {
  /// Borde y contenido en reposo; relleno al pasar el cursor o seleccionarlo.
  static const accent = LakraColors.cream;
  static const activeForeground = LakraColors.night;
  static const idleBackground = LakraColors.black;
  static const shadows = [
    BoxShadow(
      color: Color(0xA6000000),
      blurRadius: 2.5,
      offset: Offset(-1, 2.5),
    ),
    BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(-4, 9)),
  ];
}
