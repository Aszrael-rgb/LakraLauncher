import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Ficha de un juego.
abstract final class GameDetailStyle {
  static Color get backButton => LakraColors.fg;
  static Color get posterPaper => LakraColors.surface;
  static Color get posterBorder => LakraColors.accent;
  static Color get posterIcon => LakraColors.fg;
  static Color get title => LakraColors.fg;
  static Color get titleShadow => LakraColors.black;
  static Color get playTimeSticker => LakraColors.surfaceLift;
  static Color get playTimeForeground => LakraColors.fg;
  static Color get heading => LakraColors.fg;
  static Color get headingBar => LakraColors.accent;
  static Color get body => LakraColors.fg.withValues(alpha: 0.9);
  static Color get muted => LakraColors.fgDim;
  static Color get panel => LakraColors.surface;
  static Color get panelBorder => LakraColors.line;
  static Color get tagEven =>
      LakraColors.accentInk; // etiquetas de género alternas
  static Color get tagOdd => LakraColors.accentInk;
  static Color get refreshButton => LakraColors.accent;
}
