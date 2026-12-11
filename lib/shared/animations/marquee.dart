import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

/// Rótulo que se desplaza sin fin de derecha a izquierda (cinta de calle).
/// En reposo (reducir animaciones) se queda quieto.
class Marquee extends ConsumerStatefulWidget {
  const Marquee({
    super.key,
    required this.text,
    required this.style,
    this.speed = 26,
    this.gap = 48,
  });

  final String text;
  final TextStyle style;

  /// Píxeles por segundo.
  final double speed;
  final double gap;

  @override
  ConsumerState<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends ConsumerState<Marquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  double _segment = 0;

  void _measure() {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    _segment = painter.width + widget.gap;
    painter.dispose();
    _controller.duration = Duration(
      milliseconds: (_segment / widget.speed * 1000).round(),
    );
    if (!_stopped) _controller.repeat();
  }

  bool get _stopped =>
      ref.read(reduceMotionProvider) ||
      MediaQuery.maybeDisableAnimationsOf(context) == true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(Marquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _measure();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reduceMotionProvider, (_, still) {
      if (still) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    });
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final copies = (constraints.maxWidth / _segment).ceil() + 2;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: 0,
              maxWidth: double.infinity,
              child: Transform.translate(
                offset: Offset(-_controller.value * _segment, 0),
                child: child,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < copies; i++)
                  Padding(
                    padding: EdgeInsets.only(right: widget.gap),
                    child: Text(
                      widget.text,
                      maxLines: 1,
                      softWrap: false,
                      style: widget.style,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
