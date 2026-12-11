import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/mascot_image.dart';
import 'package:lakra_launcher/theme/components/logo_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Secuencia de arranque de un juego: el fondo cae a negro, la mascota
/// aparece y el nombre sube desde una máscara. Dura poco más de un segundo y se puede pasar por alto con "Reducir
/// animaciones" (quien llama decide si la muestra).
class LaunchSequence {
  LaunchSequence._(this._entry, this.completed);

  final OverlayEntry _entry;

  /// Se completa cuando la animación llega a su final.
  final Future<void> completed;

  bool _removed = false;

  /// Quita la secuencia de la pantalla (también si algo falla a medias).
  void dismiss() {
    if (_removed) return;
    _removed = true;
    _entry.remove();
  }

  static LaunchSequence show(BuildContext context, String name) {
    final done = Completer<void>();
    final entry = OverlayEntry(
      builder: (_) => _LaunchOverlay(
        name: name,
        onDone: () {
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    return LaunchSequence._(entry, done.future);
  }
}

class _LaunchOverlay extends StatefulWidget {
  const _LaunchOverlay({required this.name, required this.onDone});

  final String name;
  final VoidCallback onDone;

  @override
  State<_LaunchOverlay> createState() => _LaunchOverlayState();
}

class _LaunchOverlayState extends State<_LaunchOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _between(
    double t,
    double a,
    double b, [
    Curve curve = Curves.linear,
  ]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final veil = _between(t, 0, 0.22, Curves.easeOut);
          final draw = _between(t, 0.08, 0.72, Curves.easeOutCubic);
          final label = _between(t, 0.38, 0.7, Curves.easeOutExpo);
          final settle = _between(t, 0.0, 1.0, Curves.easeOutCubic);
          return ColoredBox(
            color: LogoStyle.ground.withValues(alpha: 0.97 * veil),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: 0.94 + 0.06 * settle,
                    child: Opacity(
                      opacity: draw,
                      child: const MascotImage(height: 260),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRect(
                    child: Align(
                      heightFactor: label,
                      child: Opacity(
                        opacity: label,
                        child: Transform.translate(
                          offset: Offset(0, 22 * (1 - label)),
                          child: Text(
                            widget.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: LakraFonts.poster,
                              fontWeight: FontWeight.w900,
                              fontSize: 34,
                              letterSpacing: 3,
                              color: LogoStyle.bone,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
