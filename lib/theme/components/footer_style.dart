import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Barra inferior de la biblioteca.
abstract final class FooterStyle {
  static const background = LakraColors.ink;
  static const shadow = Color(0xB3000000);
  static const text = LakraColors.white;
  static const error = Color(0xFFFF8A80);
}
