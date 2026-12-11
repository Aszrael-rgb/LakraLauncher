import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/home_style.dart';

/// Fondo oscuro y, encima, la imagen de fondo elegida en Configuración.
class HomeBackground extends StatelessWidget {
  const HomeBackground({
    super.key,
    required this.imagePath,
    required this.child,
  });

  /// Opacidad de la imagen de fondo sobre el fondo.
  static const imageOpacity = 0.28;

  final String? imagePath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: HomeStyle.background,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imagePath case final path?)
              Positioned.fill(
                child: Opacity(
                  opacity: imageOpacity,
                  child: Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.expand(),
                  ),
                ),
              ),
            Positioned.fill(child: child),
          ],
        ),
      ),
    );
  }
}
