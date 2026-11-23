import 'package:flutter/material.dart';

import '../theme/lakra_colors.dart';
import 'paper_kit.dart';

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
                    Icon(icon, size: 38, color: LakraColors.red),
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

/// Tecla (ESC, ALT…) dibujada como un keycap de papel.
class KeyHint extends StatelessWidget {
  const KeyHint(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: LakraColors.ink, width: 1.4),
        boxShadow: const [
          BoxShadow(color: LakraColors.ink, offset: Offset(1.5, 2)),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: LakraFonts.label,
          color: LakraColors.ink,
          fontSize: LakraText.micro,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
