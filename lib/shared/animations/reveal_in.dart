import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

bool _stillMotion(BuildContext context, WidgetRef ref) =>
    ref.watch(reduceMotionProvider) ||
    MediaQuery.maybeDisableAnimationsOf(context) == true;

/// Entrada de una pieza: sube unos píxeles mientras aparece. El retardo
/// escalonado ([index]) ordena la entrada de una cuadrícula.
class RevealIn extends ConsumerWidget {
  const RevealIn({
    super.key,
    required this.child,
    this.index = 0,
    this.stepMs = 45,
    this.maxSteps = 14,
    this.rise = 26,
  });

  final Widget child;
  final int index;
  final int stepMs;
  final int maxSteps;
  final double rise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_stillMotion(context, ref)) return child;
    final delay = index.clamp(0, maxSteps) * stepMs;
    const run = 620;
    final total = run + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutExpo),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, rise * (1 - v)),
          child: child,
        ),
      ),
    );
  }
}

/// Línea de texto que sube desde detrás de una máscara (como en las webs de
/// estudio): el texto aparece "cortado" por abajo y se asienta en su sitio.
class MaskedReveal extends ConsumerWidget {
  const MaskedReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_stillMotion(context, ref)) return child;
    final total = delay + duration;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOutExpo,
      ),
      child: child,
      builder: (context, v, child) => ClipRect(
        child: FractionalTranslation(
          translation: Offset(0, 1 - v),
          child: child,
        ),
      ),
    );
  }
}
