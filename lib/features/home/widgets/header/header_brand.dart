import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/theme/components/header_style.dart';

/// Marca pequeña en naranja sobre el título, como la firma de un grafiti.
class HeaderBrand extends StatelessWidget {
  const HeaderBrand({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Transform.rotate(
      angle: -0.02,
      child: const StencilText(
        'LAKRA LAUNCHER',
        size: 17,
        color: HeaderStyle.accent,
        outline: HeaderStyle.brandOutline,
        letterSpacing: 3,
      ),
    ),
  );
}
