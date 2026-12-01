import 'package:lakra_launcher/theme/palette.dart';

/// Cabecera: título, pestañas, búsqueda y resumen.
abstract final class HeaderStyle {
  static const accent = LakraColors.orange; // marca, subrayados y resumen
  static const text = LakraColors.cream; // pestañas y búsqueda
  static const tabHover = LakraColors.white;
  static const scrim = LakraColors.black; // degradado y fondo de la búsqueda
  static const textShadow = LakraColors.black;
  static const brandOutline = LakraColors.nightDeep;
}
