import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Tiras de rotuladora (`LabelStrip`).
abstract final class LabelStripStyle {
  static const background = LakraColors.ink;
  static const text = LakraColors.white;
  static const shadows = [
    BoxShadow(color: Color(0x80000000), blurRadius: 4, offset: Offset(-1.5, 3)),
  ];
}
