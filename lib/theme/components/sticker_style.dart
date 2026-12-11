import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Botones y etiquetas planas (antes pegatinas).
abstract final class StickerStyle {
  static Color get fill => LakraColors.accent;
  static Color get foreground => LakraColors.onAccent;
  static const rim = Color(0x00000000); // sin borde troquelado
  static Color get outline => LakraColors.onFg;
  static const shadows = <BoxShadow>[];
}
