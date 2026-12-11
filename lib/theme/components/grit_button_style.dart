import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Botones cuadrados de la cabecera (`GritButton`): línea fina de hueso que
/// se rellena al pasar el cursor o seleccionarlos.
abstract final class GritButtonStyle {
  static Color get accent => LakraColors.accent;
  static Color get activeForeground => LakraColors.onAccent;
  static Color get idleBackground => LakraColors.surface;
  static Color get border => LakraColors.accent.withValues(alpha: 0.45);
  static const shadows = <BoxShadow>[];
}
