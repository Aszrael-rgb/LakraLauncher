import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Pegatinas y botones-pegatina.
abstract final class StickerStyle {
  static const fill = LakraColors.yellow;
  static const foreground = LakraColors.ink;
  static const rim = LakraColors.white; // borde troquelado
  static const outline = LakraColors.ink;
  static const shadows = [
    BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(-1.5, 3)),
    BoxShadow(color: Color(0x59000000), blurRadius: 12, offset: Offset(-4, 9)),
  ];
}
