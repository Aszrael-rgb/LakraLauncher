import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/painters/marker_outline.dart';

/// Marco de rotulador que se dibuja a mano al aparecer.
class DrawnMarker extends ConsumerWidget {
  const DrawnMarker({
    super.key,
    required this.color,
    required this.seed,
    this.width = 4,
  });

  final Color color;
  final String seed;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still = ref.watch(reduceMotionProvider);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        painter: MarkerOutline(
          color: color,
          seed: seed,
          width: width,
          progress: value,
        ),
      ),
    );
  }
}
