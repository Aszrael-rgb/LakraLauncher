import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Ficha de un juego.
abstract final class GameDetailStyle {
  static const backButton = LakraColors.white;
  static const posterPaper = LakraColors.white;
  static const posterBorder = LakraColors.ink;
  static const posterIcon = LakraColors.white;
  static const title = LakraColors.ink;
  static const titleShadow = LakraColors.yellow;
  static const playTimeSticker = LakraColors.yellow;
  static const heading = LakraColors.ink;
  static const headingBar = LakraColors.red;
  static const tagEven = LakraColors.blue; // etiquetas de género alternas
  static const tagOdd = LakraColors.red;
  static const refreshButton = Color(0xFF6FA8DC);
}
