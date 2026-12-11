import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/title_style.dart';

/// Título grande: letra gruesa en hueso, sin efectos.
class GrungeTitle extends StatelessWidget {
  const GrungeTitle(this.text, {super.key, this.size = 58});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) =>
      StencilText(text, size: size, color: GrungeTitleStyle.color);
}
