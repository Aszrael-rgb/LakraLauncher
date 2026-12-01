import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Hojas de papel y cinta adhesiva.
abstract final class PaperStyle {
  static const sheet = LakraColors.paper;
  static const stain = Color(0xFF9A7B3F); // manchas
  static const grain = LakraColors.ink; // motas, dobleces y viñeta

  static const tape = LakraColors.tape;
  static const tapeEdge = LakraColors.ink;
  static const tapeShine = LakraColors.white;
}
