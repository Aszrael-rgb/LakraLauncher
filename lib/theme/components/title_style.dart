import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Título grande de sección (`GrungeTitle`).
abstract final class GrungeTitleStyle {
  static const outline = LakraColors.nightDeep;
  static const shadow = LakraColors.black;
  static const gradient = [
    Color(0xFFFFF8DA),
    Color(0xFFE9DDA6),
    Color(0xFFB9A96A),
  ];

  /// Color base sobre el que se aplica el degradado.
  static const mask = LakraColors.white;
}
