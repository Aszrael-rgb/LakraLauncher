import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/reveal_in.dart';
import 'package:lakra_launcher/shared/animations/spray_underline.dart';
import 'package:lakra_launcher/shared/widgets/mascot_image.dart';
import 'package:lakra_launcher/theme/components/empty_state_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Aviso cuando no hay nada que mostrar: titular grande, una línea que dice
/// qué hacer y un subrayado de spray.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          // En ventanas bajas el conjunto se encoge en vez de desbordar.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(
              width: 460,
              child: RevealIn(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // La mascota del color elegido.
                    const MascotImage(height: 150),
                    const SizedBox(height: 10),
                    Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        fontFamily: LakraFonts.poster,
                        fontWeight: FontWeight.w900,
                        fontSize: 44,
                        height: 1.05,
                        letterSpacing: 0.8,
                        color: EmptyStateStyle.title,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SprayUnderline(active: true, color: EmptyStateStyle.icon),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: TextStyle(
                        fontFamily: LakraFonts.serif,
                        fontSize: 19,
                        height: 1.35,
                        color: EmptyStateStyle.detail,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
