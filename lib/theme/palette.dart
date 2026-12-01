import 'package:flutter/material.dart';

/// Paleta base "papel y calle": papel de cartel, tinta y colores de calle.
///
/// Cambiar un color aquí lo cambia en **toda** la aplicación. Para cambiar solo
/// un componente (cabecera, carteles, tienda…) edita su archivo en
/// `theme/components/`.
abstract final class LakraColors {
  // Papel
  static const paper = Color(0xFFEFE8D6); // papel de cartel
  static const paperShade = Color(0xFFD9D0B9);
  static const tape = Color(0xFFE9D56B); // cinta adhesiva

  // Tinta
  static const ink = Color(0xFF1B1916);
  static const inkSoft = Color(0xFF55504A);
  static const subtle = Color(0xFF7A746B);

  // Colores de calle
  static const red = Color(0xFFCE1126);
  static const yellow = Color(0xFFFFD100);
  static const blue = Color(0xFF0033A0);
  static const orange = Color(0xFFF28C28);
  static const cream = Color(0xFFF1E9C9); // textos sobre el ladrillo

  // Noche
  static const night = Color(0xFF14110B); // fondo de la ventana
  static const nightDeep = Color(0xFF0E0C08); // contornos de los titulares

  // Neutros
  static const white = Colors.white;
  static const black = Colors.black;
}
