import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/theme/components/grit_button_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Botón cuadrado de la cabecera: línea fina de hueso que se rellena al pasar
/// el cursor. Con [label] se convierte en una etiqueta rectangular.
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
          lift: 2,
          scale: 1.04,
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
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      letterSpacing: 1.4,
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
                  curve: Curves.easeOutCubic,
                  padding: label == null
                      ? null
                      : const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: filled
                        ? GritButtonStyle.accent
                        : GritButtonStyle.idleBackground.withValues(
                            alpha: 0.35,
                          ),
                    border: Border.all(
                      color: filled
                          ? GritButtonStyle.accent
                          : GritButtonStyle.border,
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [content],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
