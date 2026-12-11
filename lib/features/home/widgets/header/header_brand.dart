import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/logo_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Firma sobre las pestañas: "LAKRA LAUNCHER" en letra gótica, con
/// "LAUNCHER" del color de la mascota.
class HeaderBrand extends StatelessWidget {
  const HeaderBrand({super.key});

  @override
  Widget build(BuildContext context) => RichText(
    text: TextSpan(
      style: const TextStyle(
        fontFamily: LakraFonts.brand,
        fontSize: 24,
        height: 1,
        fontWeight: FontWeight.w700,
      ),
      children: [
        TextSpan(
          text: 'LAKRA ',
          style: TextStyle(color: LogoStyle.bone),
        ),
        TextSpan(
          text: 'LAUNCHER',
          style: TextStyle(color: LogoStyle.signal),
        ),
      ],
    ),
  );
}
