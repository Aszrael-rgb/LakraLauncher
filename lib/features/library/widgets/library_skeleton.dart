import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/widgets/poster_card.dart';
import 'package:lakra_launcher/shared/animations/pulse.dart';
import 'package:lakra_launcher/theme/components/home_style.dart';

/// Portadas en blanco que parpadean mientras se escanea la biblioteca.
class LibrarySkeleton extends StatelessWidget {
  const LibrarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(36, 38, 36, 30),
      child: Wrap(
        spacing: 26,
        runSpacing: 30,
        children: [
          for (var i = 0; i < 8; i++)
            Pulse(
              child: Container(
                width: posterBaseWidth,
                height: posterBaseWidth * 1.5 + posterCaptionHeight - 10,
                decoration: BoxDecoration(
                  color: HomeStyle.skeletonFill.withValues(alpha: 0.7),
                  border: Border.all(color: HomeStyle.skeletonBorder),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
