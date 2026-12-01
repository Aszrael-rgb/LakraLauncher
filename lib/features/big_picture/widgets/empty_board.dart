import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';

/// Aviso cuando la galería está vacía.
class EmptyBoard extends StatelessWidget {
  const EmptyBoard({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Transform.rotate(
      angle: -0.03,
      child: Sticker(
        fill: BigPictureStyle.emptySticker,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: StencilText(title, size: 28),
      ),
    ),
  );
}
