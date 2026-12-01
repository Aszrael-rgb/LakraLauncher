import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pestaña en letra de cartel; la activa va en crema con una pincelada naranja.
class HeaderTab extends StatelessWidget {
  const HeaderTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 22),
      child: LiftOnHover(
        lift: 2,
        scale: 1.05,
        builder: (context, hovered, _) => GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: Motion.fast,
                style: TextStyle(
                  fontFamily: LakraFonts.poster,
                  fontSize: 22,
                  letterSpacing: 1.5,
                  color: selected
                      ? HeaderStyle.text
                      : (hovered
                            ? HeaderStyle.tabHover
                            : HeaderStyle.text.withValues(alpha: 0.5)),
                  shadows: const [
                    Shadow(
                      color: HeaderStyle.textShadow,
                      offset: Offset(-1.5, 2.5),
                      blurRadius: 3,
                    ),
                  ],
                ),
                child: Text(label),
              ),
              const SizedBox(height: 3),
              SizedBox(
                width: 46,
                height: 5,
                child: AnimatedScale(
                  duration: Motion.medium,
                  curve: Curves.easeOutBack,
                  alignment: Alignment.centerLeft,
                  scale: selected ? 1 : 0,
                  child: Transform.rotate(
                    angle: -0.02,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: HeaderStyle.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
