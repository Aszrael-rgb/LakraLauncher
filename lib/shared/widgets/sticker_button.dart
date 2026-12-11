import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/theme/components/sticker_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Botón-pegatina redondo con icono.
class StickerButton extends StatelessWidget {
  const StickerButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.icon,
    this.label,
    this.fill,
    this.angle = 0,
    this.foreground,
    this.size = 40,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? label;
  final Color? fill;
  final double angle;
  final Color? foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    final foreground = this.foreground ?? StickerStyle.foreground;
    final content = label != null
        ? Text(
            label!,
            style: TextStyle(
              fontFamily: LakraFonts.poster,
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: foreground,
              letterSpacing: 1,
            ),
          )
        : Icon(icon, color: foreground, size: size * 0.5);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: LiftOnHover(
          lift: 4,
          builder: (context, hovered, _) => GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: Sticker(
              fill: fill,
              angle: hovered ? 0 : angle,
              circle: label == null,
              padding: label == null
                  ? EdgeInsets.all(size * 0.2)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
