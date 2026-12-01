import 'package:lakra_launcher/theme/palette.dart';

/// Diálogos propios (géneros, teclado, edición). El estilo común de botones y
/// campos de texto está en `theme/app_theme.dart`.
abstract final class DialogStyle {
  static const background = LakraColors.paper;
  static const border = LakraColors.ink;
  static const title = LakraColors.ink;
  static const hint = LakraColors.inkSoft;
  static const highlight = LakraColors.red; // opción elegida
  static const field = LakraColors.white;

  // Teclado en pantalla
  static const key = LakraColors.white;
  static const keySelected = LakraColors.yellow;
  static const keyInk = LakraColors.ink;
}
