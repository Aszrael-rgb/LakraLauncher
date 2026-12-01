import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

/// Entrada escalonada de cada pieza de la persiana al cambiar de juego.
class DoorEntrance extends ConsumerWidget {
  const DoorEntrance({
    super.key,
    required this.delayMs,
    required this.child,
    this.fromOffset = const Offset(0, 26),
    this.fromAngle = 0,
    this.fromScale = 1,
  });

  final int delayMs;
  final Widget child;
  final Offset fromOffset;
  final double fromAngle;
  final double fromScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(reduceMotionProvider)) return child;
    const run = 520;
    final total = run + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutBack),
      // La entrada solo mueve una capa ya pintada (papel, sombras, texto).
      child: RepaintBoundary(child: child),
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: fromOffset * (1 - v),
          child: Transform.rotate(
            angle: fromAngle * (1 - v),
            child: Transform.scale(
              scale: fromScale + (1 - fromScale) * v,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
