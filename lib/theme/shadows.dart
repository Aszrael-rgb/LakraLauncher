import 'package:flutter/material.dart';

/// Sombra de reposo: una sola capa suave y profunda (el diseño es oscuro, así
/// que las sombras solo separan, no decoran).
const paperShadow = [
  BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 8)),
];

/// Sombra de un elemento levantado (al pasar el cursor o enfocarlo).
const liftedShadow = [
  BoxShadow(color: Color(0x99000000), blurRadius: 40, offset: Offset(0, 22)),
];
