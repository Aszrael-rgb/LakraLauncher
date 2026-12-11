import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Ventana de configuración.
abstract final class SettingsStyle {
  static Color get sectionLabel => LakraColors.fgDim;
  static Color get text => LakraColors.fg;
  static Color get secondaryText => LakraColors.fgDim;
}
