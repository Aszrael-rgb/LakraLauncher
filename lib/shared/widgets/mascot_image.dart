import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// La mascota del color elegido (el mono con Verde Nuclear).
class MascotImage extends StatelessWidget {
  const MascotImage({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    LauncherColor.from(LakraColors.tint).mascotAsset,
    height: height,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    errorBuilder: (_, _, _) => SizedBox(height: height),
  );
}
