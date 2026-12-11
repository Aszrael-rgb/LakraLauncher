import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/lift_on_hover.dart';
import 'package:lakra_launcher/shared/animations/spray_underline.dart';
import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Pestaña en letra grande. En reposo es solo contorno (vacía por dentro); al
/// pasar el cursor o activarla se rellena de hueso y se subraya con spray.
class HeaderTab extends StatelessWidget {
  const HeaderTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.fontSize = 38,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: LakraFonts.poster,
      fontWeight: FontWeight.w900,
      fontSize: fontSize,
      height: 1.05,
      letterSpacing: 1.6,
    );
    return Padding(
      padding: EdgeInsets.only(right: fontSize * 0.75),
      child: LiftOnHover(
        lift: 2,
        scale: 1.0,
        builder: (context, hovered, _) => GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: selected || hovered ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                builder: (context, fill, _) => Stack(
                  children: [
                    ExcludeSemantics(
                      child: RichText(
                        text: TextSpan(
                          text: label.toUpperCase(),
                          style: style.copyWith(color: HeaderStyle.muted),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: fill,
                      child: Text(
                        label.toUpperCase(),
                        style: style.copyWith(
                          color: selected
                              ? HeaderStyle.text
                              : HeaderStyle.tabHover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              SprayUnderline(
                active: selected,
                color: HeaderStyle.accent,
                width: fontSize * 1.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
