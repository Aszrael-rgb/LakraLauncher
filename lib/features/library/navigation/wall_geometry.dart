import 'dart:ui';

import 'package:lakra_launcher/shared/input/gamepad_input.dart';

/// Medidas del muro de carteles. El muro es perezoso (solo se construyen los
/// carteles visibles), así que la navegación con mando calcula posiciones a
/// partir de estas medidas en vez de leerlas de los widgets construidos.
class WallGeometry {
  const WallGeometry({
    required this.columns,
    required this.cardWidth,
    required this.cellHeight,
    required this.strideX,
    required this.strideY,
  });

  final int columns;
  final double cardWidth;
  final double cellHeight;
  final double strideX;
  final double strideY;

  Offset center(int index) => Offset(
    index % columns * strideX + cardWidth / 2,
    index ~/ columns * strideY + cellHeight / 2,
  );

  /// El vecino más cercano de [from] en la dirección [action], o `null` si no
  /// hay ninguno hacia ese lado.
  int? neighbor(int count, int from, GamepadAction action) {
    final origin = center(from);
    int? best;
    var bestScore = double.infinity;
    for (var i = 0; i < count; i++) {
      if (i == from) continue;
      final target = center(i);
      final dx = target.dx - origin.dx;
      final dy = target.dy - origin.dy;
      final (primary, cross) = switch (action) {
        GamepadAction.up => (-dy, dx.abs()),
        GamepadAction.down => (dy, dx.abs()),
        GamepadAction.left => (-dx, dy.abs()),
        _ => (dx, dy.abs()),
      };
      if (primary < 12) continue;
      final score = primary + cross * 2.4;
      if (score < bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best;
  }
}
