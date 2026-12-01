import 'palette.dart';

/// Familias tipográficas del sistema (Windows) para el look de calle.
abstract final class LakraFonts {
  static const ui = 'Segoe UI'; // texto general de la interfaz
  static const poster = 'Impact'; // titulares de cartel
  static const marker = 'Ink Free'; // notas a mano
  static const label = 'Courier New'; // cinta de rotuladora
}

/// Tamaños mínimos pensados para leerse a distancia (mando/TV).
abstract final class LakraText {
  static const micro = 11.0;
  static const caption = 12.0;

  /// Color por defecto de los titulares y de las notas a mano.
  static const color = LakraColors.ink;
}
