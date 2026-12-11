import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Etiquetas de plataforma y datos (`LabelStrip`).
abstract final class LabelStripStyle {
  static Color get background => LakraColors.surfaceLift;
  static Color get text => LakraColors.fg;
  static const shadows = <BoxShadow>[];
}
