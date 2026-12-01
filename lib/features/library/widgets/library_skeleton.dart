import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/widgets/poster_card.dart';
import 'package:lakra_launcher/shared/animations/pulse.dart';
import 'package:lakra_launcher/shared/utils/jitter.dart';
import 'package:lakra_launcher/theme/components/home_style.dart';

/// Carteles en blanco que parpadean mientras se escanea la biblioteca.
class LibrarySkeleton extends StatelessWidget {
  const LibrarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 30, 32, 30),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 30,
        runSpacing: 34,
        children: [
          for (var i = 0; i < 8; i++)
            Pulse(
              child: Transform.rotate(
                angle: Jitter('skeleton$i').range(-0.04, 0.04),
                child: Container(
                  width: posterBaseWidth,
                  height: posterBaseWidth * 1.5 + 50,
                  decoration: BoxDecoration(
                    color: HomeStyle.skeletonFill.withValues(alpha: 0.7),
                    border: Border.all(
                      color: HomeStyle.skeletonBorder.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
