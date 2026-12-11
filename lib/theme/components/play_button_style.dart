import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Botón "JUGAR": relleno del color de la mascota.
abstract final class PlayButtonStyle {
  static Color get fill => LakraColors.accent;
  static Color get foreground => LakraColors.onAccent;
}
