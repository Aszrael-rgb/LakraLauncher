import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pestaña inclinada (Biblioteca o Favoritos) de la barra superior.
class BigPicturePill extends StatelessWidget {
  const BigPicturePill({
    super.key,
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.medium,
    curve: Curves.easeOutBack,
    transformAlignment: Alignment.center,
    transform: Matrix4.rotationZ(selected ? -0.04 : 0),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    decoration: BoxDecoration(
      color: selected ? BigPictureStyle.pillSelected : Colors.transparent,
      border: Border.all(
        color: selected
            ? BigPictureStyle.pillSelectedInk
            : BigPictureStyle.pillIdle,
        width: 2,
      ),
      boxShadow: selected
          ? const [
              BoxShadow(
                color: BigPictureStyle.pillSelectedInk,
                offset: Offset(3, 3),
              ),
            ]
          : null,
    ),
    child: Text(
      label,
      style: TextStyle(
        fontFamily: LakraFonts.poster,
        fontSize: 17,
        letterSpacing: 1,
        color: selected
            ? BigPictureStyle.pillSelectedInk
            : BigPictureStyle.pillIdle,
      ),
    ),
  );
}
