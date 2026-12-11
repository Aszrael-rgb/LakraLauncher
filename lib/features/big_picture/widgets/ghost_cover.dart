import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/theme/motion.dart';

/// La portada enfocada aparece muy desenfocada al fondo, como un resplandor.
class GhostCover extends StatelessWidget {
  const GhostCover({super.key, required this.game});

  final Game? game;

  @override
  Widget build(BuildContext context) {
    final game = this.game;
    final Widget image;
    if (game?.coverPath != null) {
      image = Image.file(
        File(game!.coverPath!),
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => const SizedBox.expand(),
      );
    } else if (game?.automaticCoverUrl != null) {
      image = Image.network(
        game!.automaticCoverUrl!,
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => const SizedBox.expand(),
      );
    } else {
      image = const SizedBox.expand();
    }
    return AnimatedSwitcher(
      duration: Motion.slow,
      child: SizedBox.expand(
        key: ValueKey(game?.id),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Opacity(opacity: 0.32, child: image),
        ),
      ),
    );
  }
}
