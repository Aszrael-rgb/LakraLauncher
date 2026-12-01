import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/motion.dart';

/// Pasa a escala de grises (y baja el brillo) cuando [amount] es 0.
class Desaturate extends StatelessWidget {
  const Desaturate({super.key, required this.amount, required this.child});

  final double amount;
  final Widget child;

  static ColorFilter _filter(double s) {
    final k = 0.62 + 0.38 * s;
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final i = 1 - s;
    return ColorFilter.matrix(<double>[
      (r * i + s) * k, g * i * k, b * i * k, 0, 0, //
      r * i * k, (g * i + s) * k, b * i * k, 0, 0, //
      r * i * k, g * i * k, (b * i + s) * k, 0, 0, //
      0, 0, 0, 1, 0, //
    ]);
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: amount),
    duration: Motion.medium,
    builder: (context, value, child) =>
        ColorFiltered(colorFilter: _filter(value), child: child),
    child: child,
  );
}
