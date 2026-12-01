import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Modo Big Picture.
abstract final class BigPictureStyle {
  // Barra superior
  static const badgeBackground = LakraColors.ink;
  static const badgeText = LakraColors.white;
  static const clockSticker = LakraColors.yellow;
  static const pillSelected = LakraColors.yellow;
  static const pillSelectedInk = LakraColors.ink;
  static const pillIdle = Color(0xFFB9B28A);

  // Cartel central
  static const posterPaper = LakraColors.white;
  static const posterBorder = LakraColors.ink;
  static const posterShadow = LakraColors.black;
  static const fallbackIcon = LakraColors.white;

  // Información y pie
  static const title = LakraColors.cream;
  static const titleOutline = LakraColors.nightDeep;
  static const tags = LakraColors.orange;
  static const bottomBar = LakraColors.ink;
  static const emptySticker = LakraColors.white;
}
