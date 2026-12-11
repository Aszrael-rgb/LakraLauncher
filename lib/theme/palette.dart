import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colores que se pueden elegir en Configuración. Cada uno trae su mascota,
/// que asoma por la esquina del launcher (ver `windows/runner/mascot_overlay`).
enum LauncherColor {
  verdeNuclear('Verde Nuclear', Color(0xFF00C40D), 'verde-nuclear'),
  ochoM('8M', Color(0xFF6B00B8), '8m'),
  rojoPuton('Rojo Puton', Color(0xFFFF0000), 'rojo-puton'),
  pastasSonrientes('Pastas Sonrientes', Color(0xFF00FFF2), 'pastas-sonrientes'),
  peppa('Peppa', Color(0xFFFF58CA), 'peppa'),
  doritosBlue('Doritos Blue', Color(0xFF2A43FF), 'doritos-blue'),
  polvitoMagico('Polvito Magico', Color(0xFFFFFFFF), 'polvito-magico');

  const LauncherColor(this.label, this.color, this.mascotFolder);

  final String label;
  final Color color;

  /// Carpeta de `assets/images/mascots/` con la mascota de este color.
  final String mascotFolder;

  /// Ruta del asset de la mascota.
  String get mascotAsset => 'assets/images/mascots/$mascotFolder/mascot.png';

  /// El color con exactamente este valor, o null si no es ninguno.
  static LauncherColor? of(Color color) {
    for (final preset in values) {
      if (preset.color.toARGB32() == color.toARGB32()) return preset;
    }
    return null;
  }

  /// El color guardado o Verde Nuclear (el del mono) si no es ninguno.
  static LauncherColor from(Color color) => of(color) ?? verdeNuclear;
}

/// Paleta del launcher: fondo casi negro, texto hueso y un color de acento
/// ([tint]) que cambia con la mascota elegida.
///
/// Los nombres son semánticos y algunos valores dependen de [tint], por eso
/// son getters. Cambiar un valor aquí lo cambia en **toda** la aplicación;
/// para un solo componente edita su archivo en `theme/components/`.
abstract final class LakraColors {
  /// Color de acento elegido. Lo fija la aplicación al leer los ajustes.
  static Color tint = defaultTint;

  static const defaultTint = Color(0xFF00C40D);

  /// Color guardado en los ajustes (ARGB); si no es de ninguna mascota se
  /// vuelve al verde del mono.
  static Color fromStored(int? argb) =>
      argb == null ? defaultTint : LauncherColor.from(Color(argb)).color;

  /// Contraste WCAG entre dos colores (1 a 21).
  static double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  /// [color] tal cual si contrasta al menos [ratio] con [against]; si no, lo
  /// acerca a [toward] (blanco por defecto) hasta que se lea bien.
  static Color legible(
    Color color,
    Color against,
    double ratio, {
    Color toward = white,
  }) {
    var out = color;
    for (var t = 0.1; t <= 1.0 && contrast(out, against) < ratio; t += 0.1) {
      out = Color.lerp(color, toward, t)!;
    }
    return out;
  }

  /// Mezcla [base] con el acento en proporción [amount] (0 a 1).
  static Color _dye(Color base, double amount) =>
      Color.lerp(base, tint, amount)!;

  // Fondo y superficies: negro con un poco del color de la mascota.
  static Color get bg => _dye(const Color(0xFF0B0D0C), 0.04);
  static Color get bgDeep => _dye(const Color(0xFF060707), 0.02);
  static Color get surface => _dye(const Color(0xFF111412), 0.05);
  static Color get surfaceLift => _dye(const Color(0xFF181C19), 0.07);

  /// Bordes de campos y paneles: al menos 3:1 para que se vean.
  static Color get line =>
      legible(_dye(const Color(0xFF2E3330), 0.30), surfaceLift, 3);

  // Texto: hueso y gris, iguales con cualquier mascota.
  static const fg = Color(0xFFECEBE5);
  static const fgDim = Color(0xFF9CA39E);

  /// Lo que se pone sobre algo relleno con [fg].
  static const onFg = Color(0xFF0B0D0C);

  /// Acento de la mascota para rellenos y bordes.
  static Color get accent => tint;

  /// Acento para texto e iconos: se aclara si no se lee sobre el fondo.
  static Color get accentInk => legible(tint, surfaceLift, 4.5);

  /// Texto sobre un relleno de [accent]: negro o blanco, el que más se lea.
  static Color get onAccent =>
      contrast(black, tint) >= contrast(white, tint) ? black : white;

  // Fondo del muro (degradado de arriba a abajo).
  static List<Color> get ground => [
    _dye(const Color(0xFF0E110F), 0.05),
    _dye(const Color(0xFF080A09), 0.03),
    _dye(const Color(0xFF0C0F0D), 0.05),
  ];

  // Neutros
  static const white = Colors.white;
  static const black = Colors.black;
  static const transparent = Colors.transparent;
}
