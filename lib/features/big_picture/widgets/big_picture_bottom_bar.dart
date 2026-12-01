import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/button_prompts.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';

/// Pie con los botones del mando.
class BigPictureBottomBar extends StatelessWidget {
  const BigPictureBottomBar({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
    color: BigPictureStyle.bottomBar,
    width: double.infinity,
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: ButtonPromptBar(
        large: true,
        onDark: true,
        prompts: [
          ('A', 'Jugar'),
          ('B', 'Salir de Big Picture'),
          ('X', 'Buscar'),
          ('LB/RB', 'Saltar 5'),
          ('↑ ↓', 'Favoritos'),
        ],
      ),
    ),
  );
}
