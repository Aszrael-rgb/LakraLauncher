import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/paper_sheet.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/tape.dart';
import 'package:lakra_launcher/theme/components/empty_state_style.dart';

/// Nota pegada en la pared cuando no hay nada que mostrar.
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
          constraints: const BoxConstraints(maxWidth: 360),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              PaperSheet(
                seed: 'empty:$title',
                angle: -0.025,
                padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 38, color: EmptyStateStyle.icon),
                    const SizedBox(height: 10),
                    StencilText(title, size: 26, align: TextAlign.center),
                    const SizedBox(height: 8),
                    MarkerText(detail, size: 16, align: TextAlign.center),
                  ],
                ),
              ),
              const Positioned(top: -10, child: Tape(width: 80)),
            ],
          ),
        ),
      ),
    );
  }
}
