import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/launcher_settings_provider.dart';

/// Duraciones y curvas compartidas para que todo el launcher se sienta igual.
abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 520);
  static const curve = Curves.easeOutCubic;
  static const emphasized = Curves.easeInOutCubicEmphasized;
}

/// `true` cuando el usuario (o el sistema) pidió reducir las animaciones.
final reduceMotionProvider = Provider<bool>(
  (ref) =>
      ref.watch(launcherSettingsProvider).valueOrNull?.reduceMotion ?? false,
);

/// Aparece con fundido y desplazamiento, escalonado según [index].
class StaggeredEntrance extends ConsumerWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.offset = const Offset(0, 18),
    this.stepMs = 45,
    this.maxSteps = 14,
  });

  final int index;
  final Widget child;
  final Offset offset;
  final int stepMs;
  final int maxSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disabled =
        ref.watch(reduceMotionProvider) ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (disabled) return child;

    final delay = (index.clamp(0, maxSteps)) * stepMs;
    final total = Motion.medium.inMilliseconds + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Motion.curve),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(offset.dx * (1 - value), offset.dy * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}
