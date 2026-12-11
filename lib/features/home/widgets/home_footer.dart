import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/marquee.dart';
import 'package:lakra_launcher/shared/widgets/button_prompts.dart';
import 'package:lakra_launcher/shared/widgets/key_hint.dart';
import 'package:lakra_launcher/theme/components/footer_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pie de la biblioteca: botones del mando, una cinta de texto que corre por
/// el centro y el atajo para mostrar el launcher. Si hay un error al lanzar un
/// juego, ocupa el lugar de todo lo demás.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key, this.error});

  final String? error;

  static const _ticker = 'LAKRA  —  TU BIBLIOTECA  —  TU CALLE  —  ';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: FooterStyle.line),
        _bar(),
      ],
    );
  }

  Widget _bar() {
    final error = this.error;
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      color: FooterStyle.background,
      child: error != null
          ? Align(
              alignment: Alignment.centerLeft,
              child: Text(
                error,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: LakraFonts.label,
                  color: FooterStyle.error,
                  fontSize: LakraText.caption,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final showTicker = constraints.maxWidth >= 1180;
                final showLabel = constraints.maxWidth >= 1000;
                const bar = FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ButtonPromptBar(
                    onDark: true,
                    prompts: [
                      ('A', 'Abrir'),
                      ('X', 'Buscar'),
                      ('LB/RB', 'Pestañas'),
                      ('Start+Back', 'Big Picture'),
                    ],
                  ),
                );
                return Row(
                  children: [
                    if (showTicker) ...[
                      bar,
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Marquee(
                            text: _ticker,
                            gap: 0,
                            style: TextStyle(
                              fontFamily: LakraFonts.poster,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              letterSpacing: 4,
                              color: FooterStyle.ticker,
                            ),
                          ),
                        ),
                      ),
                    ] else
                      const Expanded(child: bar),
                    const SizedBox(width: 12),
                    const KeyHint('ALT'),
                    const SizedBox(width: 4),
                    const KeyHint('ESPACIO'),
                    if (showLabel) ...[
                      const SizedBox(width: 10),
                      Text(
                        'Mostrar u ocultar',
                        style: TextStyle(
                          fontFamily: LakraFonts.label,
                          color: FooterStyle.text,
                          fontSize: LakraText.caption,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}
