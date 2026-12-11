import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pestaña (Biblioteca o Favoritos) de la barra superior: la activa va en
/// hueso con una línea roja debajo; la otra, apagada.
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
    curve: Curves.easeOutCubic,
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: selected ? BigPictureStyle.pillLine : Colors.transparent,
          width: 3,
        ),
      ),
    ),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(
        fontFamily: LakraFonts.poster,
        fontWeight: FontWeight.w900,
        fontSize: 20,
        letterSpacing: 2,
        color: selected
            ? BigPictureStyle.pillSelected
            : BigPictureStyle.pillIdle,
      ),
    ),
  );
}
