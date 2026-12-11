import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/play_button_style.dart';

/// Botón "JUGAR": relleno del color de la mascota. Cada
/// pantalla ajusta el tamaño; los colores salen de [PlayButtonStyle]. El
/// ángulo y el radio se aceptan por compatibilidad pero ya no se usan.
class PlayStamp extends StatelessWidget {
  const PlayStamp({
    super.key,
    required this.angle,
    required this.radius,
    required this.padding,
    required this.iconSize,
    required this.gap,
    required this.textSize,
    required this.letterSpacing,
    this.glow = false,
  });

  final double angle;
  final double radius;
  final EdgeInsets padding;
  final double iconSize;
  final double gap;
  final double textSize;
  final double letterSpacing;

  /// Resplandor del color de la mascota bajo el botón (al pasar el cursor).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: padding,
      decoration: BoxDecoration(
        color: PlayButtonStyle.fill,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: PlayButtonStyle.fill.withValues(alpha: glow ? 0.55 : 0.0),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            offset: Offset(glow ? 0.12 : 0, 0),
            child: Icon(
              Icons.play_arrow_rounded,
              size: iconSize,
              color: PlayButtonStyle.foreground,
            ),
          ),
          SizedBox(width: gap),
          StencilText(
            'JUGAR',
            size: textSize,
            color: PlayButtonStyle.foreground,
            letterSpacing: letterSpacing,
          ),
        ],
      ),
    );
  }
}
