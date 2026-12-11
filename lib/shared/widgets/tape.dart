import 'package:flutter/material.dart';

/// Antes era cinta adhesiva; en el diseño actual no se dibuja nada, pero se
/// mantiene para no romper las pantallas que aún la colocan.
class Tape extends StatelessWidget {
  const Tape({
    super.key,
    this.width = 64,
    this.height = 20,
    this.angle = -0.08,
    this.color,
  });

  final double width;
  final double height;
  final double angle;
  final Color? color;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
