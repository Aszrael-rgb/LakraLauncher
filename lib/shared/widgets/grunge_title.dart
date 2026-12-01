import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/title_style.dart';

/// Título grande de sección: stencil crema envejecido con contorno oscuro.
class GrungeTitle extends StatelessWidget {
  const GrungeTitle(this.text, {super.key, this.size = 58});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.012,
      child: Stack(
        children: [
          StencilText(
            text,
            size: size,
            color: Colors.transparent,
            outline: GrungeTitleStyle.outline,
            shadow: GrungeTitleStyle.shadow.withValues(alpha: 0.55),
            letterSpacing: 3,
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: GrungeTitleStyle.gradient,
            ).createShader(rect),
            child: StencilText(
              text,
              size: size,
              color: GrungeTitleStyle.mask,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }
}
