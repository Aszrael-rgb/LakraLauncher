import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// La tienda de la esquina.
abstract final class StoreStyle {
  // Toldo
  static const awningStripe = LakraColors.red;
  static const awningStripeAlt = LakraColors.white;
  static const awningLine = LakraColors.ink;

  // Rótulo
  static const signBackground = LakraColors.ink;
  static const signBorder = LakraColors.yellow;
  static const signText = LakraColors.white;
  static const signShadows = [
    BoxShadow(color: Color(0x99000000), offset: Offset(-2, 4), blurRadius: 3),
    BoxShadow(color: Color(0x73000000), offset: Offset(-8, 16), blurRadius: 22),
  ];
  static const tagline = LakraColors.cream;

  // Botones y búsqueda
  static const backButton = LakraColors.white;
  static const sourceButton = LakraColors.white;
  static const sourceButtonSelected = LakraColors.yellow;
  static const searchBackground = LakraColors.white;
  static const searchInk = LakraColors.ink; // borde, icono y texto
  static const searchHint = LakraColors.subtle;
  static const searchCursor = LakraColors.red;

  // Fichas
  static const cardPaper = LakraColors.white;
  static const cardBorder = LakraColors.ink;
  static const cardImageBackground = LakraColors.paperShade;
  static const cardTag = LakraColors.red;

  // Avisos
  static const loadingSticker = LakraColors.yellow;
  static const spinner = LakraColors.ink;
  static const messageIcon = LakraColors.red;
  static const retryButton = LakraColors.yellow;
}
