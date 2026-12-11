import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/game_detail_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Encabezado de apartado con una barra de color.
class DetailHeading extends StatelessWidget {
  const DetailHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 22, height: 3, color: GameDetailStyle.headingBar),
      const SizedBox(width: 8),
      Text(
        text,
        style: TextStyle(
          fontFamily: LakraFonts.poster,
          fontWeight: FontWeight.w900,
          fontSize: 17,
          letterSpacing: 1.5,
          color: GameDetailStyle.heading,
        ),
      ),
    ],
  );
}
