import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

/// Se "pega" con un pequeño rebote y se endereza, con retardo escalonado.
class PasteIn extends ConsumerWidget {
  const PasteIn({
    super.key,
    required this.index,
    required this.child,
    this.startAngle = 0.07,
    this.stepMs = 40,
    this.maxSteps = 16,
  });

  final int index;
  final Widget child;
  final double startAngle;
  final int stepMs;
  final int maxSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still =
        ref.watch(reduceMotionProvider) ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (still) return child;

    final delay = index.clamp(0, maxSteps) * stepMs;
    const run = 420;
    final total = run + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -26 * (1 - v)),
          child: Transform.rotate(
            angle: startAngle * (1 - v),
            child: Transform.scale(scale: 1.18 - 0.18 * v, child: child),
          ),
        ),
      ),
    );
  }
}
