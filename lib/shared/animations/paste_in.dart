import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/reveal_in.dart';

/// Entrada escalonada de una pieza de la cuadrícula o de una lista. Mantiene
/// el nombre histórico; ahora es un [RevealIn] (sube mientras aparece).
class PasteIn extends StatelessWidget {
  const PasteIn({
    super.key,
    required this.index,
    required this.child,
    this.startAngle = 0,
    this.stepMs = 45,
    this.maxSteps = 14,
  });

  final int index;
  final Widget child;

  /// Se ignora: ya no se inclina nada. Se conserva por compatibilidad.
  final double startAngle;
  final int stepMs;
  final int maxSteps;

  @override
  Widget build(BuildContext context) =>
      RevealIn(index: index, stepMs: stepMs, maxSteps: maxSteps, child: child);
}
