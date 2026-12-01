import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/button_prompts.dart';
import 'package:lakra_launcher/shared/widgets/key_hint.dart';
import 'package:lakra_launcher/theme/components/footer_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pie de la biblioteca: botones del mando o el error al lanzar un juego.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: const BoxDecoration(
        color: FooterStyle.background,
        boxShadow: [
          BoxShadow(
            color: FooterStyle.shadow,
            blurRadius: 22,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: error != null
                ? Text(
                    error,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: LakraFonts.label,
                      color: FooterStyle.error,
                      fontSize: LakraText.caption,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : const ButtonPromptBar(
                    onDark: true,
                    prompts: [
                      ('A', 'Abrir'),
                      ('X', 'Buscar'),
                      ('LB/RB', 'Pestañas'),
                      ('Start+Back', 'Big Picture'),
                    ],
                  ),
          ),
          const KeyHint('ALT'),
          const SizedBox(width: 4),
          const KeyHint('SPACE'),
          const SizedBox(width: 8),
          const Text(
            'mostrar',
            style: TextStyle(
              fontFamily: LakraFonts.label,
              color: FooterStyle.text,
              fontSize: LakraText.caption,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
