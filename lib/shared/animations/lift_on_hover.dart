import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/theme/motion.dart';

/// Elevación al pasar el cursor: el widget se endereza, sube y crece un poco.
class LiftOnHover extends ConsumerStatefulWidget {
  const LiftOnHover({
    super.key,
    required this.builder,
    this.lift = 8,
    this.scale = 1.05,
    this.straighten = true,
    this.pressedScale = 0.96,
    this.tilt = 0,
  });

  final Widget Function(BuildContext context, bool hovered, bool pressed)
  builder;
  final double lift;
  final double scale;
  final bool straighten;
  final double pressedScale;

  /// Inclinación máxima (radianes) hacia el cursor, con perspectiva. 0 = sin
  /// inclinación.
  final double tilt;

  @override
  ConsumerState<LiftOnHover> createState() => _LiftOnHoverState();
}

class _LiftOnHoverState extends ConsumerState<LiftOnHover> {
  bool _hovered = false;
  bool _pressed = false;

  /// Posición del cursor para la inclinación. Va aparte del estado para que
  /// seguirlo solo mueva la transformación, sin reconstruir el contenido.
  final _pointer = ValueNotifier<Offset>(Offset.zero);

  void _track(PointerHoverEvent event) {
    final size = context.size;
    if (widget.tilt == 0 || size == null || size.isEmpty) return;
    _pointer.value = Offset(
      (event.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
      (event.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = ref.watch(reduceMotionProvider);
    final dy = still || !_hovered ? 0.0 : -widget.lift;
    final scale = _pressed
        ? widget.pressedScale
        : (_hovered && !still ? widget.scale : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onHover: _track,
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
        _pointer.value = Offset.zero;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: ValueListenableBuilder<Offset>(
          valueListenable: _pointer,
          // En su propia capa: al moverse solo se recompone, no se repinta.
          child: RepaintBoundary(
            child: widget.builder(context, _hovered, _pressed),
          ),
          builder: (context, pointer, child) {
            final tilt = still || !_hovered
                ? Offset.zero
                : pointer * widget.tilt;
            return AnimatedContainer(
              duration: Motion.medium,
              curve: Curves.easeOutBack,
              transformAlignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..translateByDouble(0.0, dy, 0.0, 1.0)
                ..rotateX(-tilt.dy)
                ..rotateY(tilt.dx)
                ..scaleByDouble(scale, scale, 1.0, 1.0),
              child: child,
            );
          },
        ),
      ),
    );
  }
}
