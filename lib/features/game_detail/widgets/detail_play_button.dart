import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';

/// El botón JUGAR: rectángulo rojo grande con resplandor al pasar el cursor.
class DetailPlayButton extends StatelessWidget {
  const DetailPlayButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LiftOnHover(
      lift: 3,
      scale: 1.04,
      builder: (context, hovered, _) => GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          label: 'Jugar',
          child: PlayStamp(
            angle: 0,
            radius: 0,
            glow: hovered,
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
            iconSize: 34,
            gap: 8,
            textSize: 34,
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }
}
