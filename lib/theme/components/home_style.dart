import 'package:lakra_launcher/theme/palette.dart';

/// Fondo de la ventana principal y carteles de carga.
abstract final class HomeStyle {
  /// También es el color de la ventana antes de que cargue la interfaz.
  static const background = LakraColors.night;
  static const skeletonFill = LakraColors.paper;
  static const skeletonBorder = LakraColors.inkSoft;
}
