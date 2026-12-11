import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Hojas de papel y cinta (diálogos y notas).
abstract final class PaperStyle {
  static Color get sheet => LakraColors.surfaceLift;
  static Color get stain => LakraColors.line; // manchas
  static Color get grain => LakraColors.onFg; // motas y viñeta

  static Color get tape => LakraColors.surfaceLift;
  static Color get tapeEdge => LakraColors.onFg;
  static Color get tapeShine => LakraColors.white;
}
