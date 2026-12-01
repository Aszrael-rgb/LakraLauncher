import 'package:lakra_launcher/theme/palette.dart';

/// Carteles del muro (vista de cuadrícula).
abstract final class PosterStyle {
  static const paper = LakraColors.white;
  static const border = LakraColors.ink;

  // Botones sobre el cartel
  static const favoriteOn = LakraColors.yellow;
  static const favoriteOff = LakraColors.white;
  static const editButton = LakraColors.white;
  static const removeButton = LakraColors.red;
  static const removeIcon = LakraColors.white;

  // Cartel sin portada
  static const fallbackLetter = LakraColors.white;
  static const fallbackShadow = LakraColors.ink;

  /// Oscurece la copia desenfocada que rellena las portadas no verticales.
  static const backdropDim = LakraColors.black;
}
