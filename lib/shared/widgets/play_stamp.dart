import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/theme/components/play_button_style.dart';

/// Sello rojo "JUGAR". Cada pantalla ajusta el tamaño; los colores salen de
/// [PlayButtonStyle].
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
  });

  final double angle;
  final double radius;
  final EdgeInsets padding;
  final double iconSize;
  final double gap;
  final double textSize;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Sticker(
      fill: PlayButtonStyle.fill,
      angle: angle,
      radius: radius,
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.play_arrow_rounded,
            size: iconSize,
            color: PlayButtonStyle.foreground,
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
