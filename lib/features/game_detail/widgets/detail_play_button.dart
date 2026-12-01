import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/widgets/play_stamp.dart';

/// El botón JUGAR es un sello rojo enorme.
class DetailPlayButton extends StatelessWidget {
  const DetailPlayButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LiftOnHover(
      lift: 6,
      scale: 1.07,
      builder: (context, hovered, _) => GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          label: 'Jugar',
          child: PlayStamp(
            angle: hovered ? 0 : -0.04,
            radius: 6,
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
