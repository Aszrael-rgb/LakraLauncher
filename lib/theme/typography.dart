import 'package:flutter/material.dart';

import 'palette.dart';

/// Familias tipográficas, las de Lakra de siempre.
///
/// * [brand] (UnifrakturCook): letra gótica del nombre "LAKRA LAUNCHER".
/// * [poster] (Segoe UI, peso Black): titulares y nombres de juego, gruesos.
/// * [ui] (Segoe UI): texto general de la interfaz.
/// * [label] (Segoe UI, seminegrita): etiquetas pequeñas en mayúsculas.
abstract final class LakraFonts {
  static const brand = 'UnifrakturCook';
  static const ui = 'Segoe UI';
  static const poster = 'Segoe UI'; // titulares (w900)
  static const marker = 'Segoe UI'; // nombres de juego (w700)
  static const serif = 'Segoe UI'; // textos largos
  static const label = 'Segoe UI'; // etiquetas (w600)
}

/// Tamaños mínimos pensados para leerse a distancia (mando/TV).
abstract final class LakraText {
  static const micro = 12.0;
  static const caption = 13.0;
  static const body = 15.0;

  /// Color por defecto de los titulares.
  static Color get color => LakraColors.fg;
}
