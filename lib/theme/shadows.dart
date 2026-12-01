import 'package:flutter/material.dart';

/// Sombra de reposo en tres capas: contacto (pegado a la pared), principal y
/// ambiente. El foco está arriba a la derecha, así que cae hacia abajo a la
/// izquierda.
const paperShadow = [
  BoxShadow(
    color: Color(0x8C000000),
    blurRadius: 2.5,
    offset: Offset(-1.5, 2.5),
  ),
  BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(-5, 11)),
  BoxShadow(color: Color(0x40000000), blurRadius: 34, offset: Offset(-10, 24)),
];

/// Sombra de un elemento levantado de la pared (al pasar el cursor o
/// enfocarlo): más lejana, más amplia y más difusa.
const liftedShadow = [
  BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(-2, 4)),
  BoxShadow(color: Color(0x99000000), blurRadius: 26, offset: Offset(-12, 26)),
  BoxShadow(color: Color(0x59000000), blurRadius: 56, offset: Offset(-20, 46)),
];
