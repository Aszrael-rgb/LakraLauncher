import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/theme/components/lights_style.dart';

/// Al abrir el programa, la luz del foco tarda en encenderse y parpadea,
/// como un fluorescente viejo. Es una capa oscura que se aparta sola.
class LightsOnOverlay extends ConsumerStatefulWidget {
  const LightsOnOverlay({super.key});

  @override
  ConsumerState<LightsOnOverlay> createState() => _LightsOnOverlayState();
}

class _LightsOnOverlayState extends ConsumerState<LightsOnOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  late final Animation<double> _dark = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.96), weight: 12),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 0.3), weight: 6),
    TweenSequenceItem(tween: Tween(begin: 0.3, end: 0.85), weight: 5),
    TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.12), weight: 7),
    TweenSequenceItem(tween: Tween(begin: 0.12, end: 0.55), weight: 5),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.55,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
  ]).animate(_controller);

  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _done = true);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(reduceMotionProvider)) {
        setState(() => _done = true);
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _dark,
        builder: (context, _) => ColoredBox(
          color: LightsStyle.darkness.withValues(alpha: _dark.value),
        ),
      ),
    );
  }
}
