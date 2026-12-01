import 'package:flutter/material.dart';

import 'palette.dart';

/// Un color de acento con su nombre.
class AccentOption {
  const AccentOption(this.name, this.color);

  final String name;
  final Color color;
}

/// Colores de acento que se pueden elegir en Configuración.
///
/// El ajuste guardado es la posición en la lista: añade los nuevos al final.
const launcherAccentOptions = <AccentOption>[
  AccentOption('Verde Nuclear', Color.fromARGB(255, 0, 196, 13)),
  AccentOption('8M', Color.fromARGB(255, 107, 0, 184)),
  AccentOption('Rojo Puton', Color.fromARGB(255, 255, 0, 0)),
  AccentOption('Pastas Sonrientes', Color.fromARGB(255, 0, 255, 242)),
  AccentOption('Peppa', Color.fromARGB(255, 255, 88, 202)),
  AccentOption('Doritos Blue', Color.fromARGB(255, 42, 67, 255)),
  AccentOption('Polvito Magico', Color.fromARGB(255, 255, 255, 255)),
];

/// Color del marco de selección. Con acento blanco no se vería sobre el papel,
/// así que se usa el rojo.
Color markerColorFor(Color accent) =>
    accent == Colors.white ? LakraColors.red : accent;
