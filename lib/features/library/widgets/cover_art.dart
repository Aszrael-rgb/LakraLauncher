import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';

/// Proveedor de imagen de la portada de [game] (archivo propio o URL).
ImageProvider? coverProviderFor(Game game, {int cacheWidth = 420}) {
  final ImageProvider? base = game.coverPath != null
      ? FileImage(File(game.coverPath!))
      : game.automaticCoverUrl != null
      ? NetworkImage(game.automaticCoverUrl!)
      : null;
  return base == null ? null : ResizeImage(base, width: cacheWidth);
}

/// Portada que siempre llena su marco.
///
/// Si la imagen no tiene proporción de póster se recorta por el centro (o por
/// [alignment]) en lugar de dejar bandas vacías o desenfocadas: el marco nunca
/// muestra un hueco. Aparece con un fundido al cargar y, si falla, se pinta
/// [fallback].
class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.image,
    required this.fallback,
    this.alignment = Alignment.topCenter,
  });

  final ImageProvider image;
  final Widget fallback;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image(
      image: image,
      fit: BoxFit.cover,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
      frameBuilder: (context, child, frame, sync) {
        if (sync) return child;
        return Stack(
          fit: StackFit.expand,
          children: [
            fallback,
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
    );
  }
}
