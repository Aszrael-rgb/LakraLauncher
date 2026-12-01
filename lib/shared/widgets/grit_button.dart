import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/theme/components/grit_button_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Botón de menú de calle: círculo oscuro con borde crema que se rellena al
/// pasar el cursor. Con [label] se convierte en una etiqueta rectangular.
class GritButton extends StatelessWidget {
  const GritButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.label,
    this.selected = false,
    this.size = 42,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? label;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: LiftOnHover(
          lift: 3,
          scale: 1.08,
          builder: (context, hovered, _) {
            final filled = hovered || selected;
            final fg = filled
                ? GritButtonStyle.activeForeground
                : GritButtonStyle.accent;
            final content = label != null
                ? Text(
                    label!,
                    style: TextStyle(
                      fontFamily: LakraFonts.poster,
                      fontSize: 16,
                      letterSpacing: 1.2,
                      color: fg,
                    ),
                  )
                : Icon(icon, size: size * 0.5, color: fg);
            return GestureDetector(
              onTap: onPressed,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: size,
                width: label == null ? size : null,
                child: AnimatedContainer(
                  duration: Motion.fast,
                  padding: label == null
                      ? null
                      : const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: label == null ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: label == null
                        ? null
                        : BorderRadius.circular(2),
                    color: filled
                        ? GritButtonStyle.accent
                        : GritButtonStyle.idleBackground.withValues(alpha: 0.5),
                    border: Border.all(color: GritButtonStyle.accent, width: 2),
                    boxShadow: GritButtonStyle.shadows,
                  ),
                  child: content,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
