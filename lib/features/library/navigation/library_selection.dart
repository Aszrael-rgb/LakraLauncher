import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/navigation/wall_geometry.dart';
import 'package:lakra_launcher/features/library/widgets/game_list.dart';
import 'package:lakra_launcher/features/library/widgets/poster_wall.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';

/// Juego enfocado en la biblioteca y desplazamiento de sus dos vistas.
///
/// Va aparte del estado de la página para que cambiar de juego (al pasar el
/// cursor o con el mando) no reconstruya toda la biblioteca.
class LibrarySelection {
  final index = ValueNotifier<int>(0);
  final wallScroll = ScrollController();
  final listScroll = ScrollController();

  /// Medidas del muro en el último diseño; `null` hasta que se dibuja.
  WallGeometry? wall;

  bool _disposed = false;

  /// Mueve la selección con la cruceta o el stick y la deja a la vista.
  void move(GamepadAction action, int count, GameViewMode viewMode) {
    if (count == 0) return;

    final from = index.value.clamp(0, count - 1).toInt();
    var next = from;
    if (viewMode == GameViewMode.list) {
      next = switch (action) {
        GamepadAction.up => from - 1,
        GamepadAction.down => from + 1,
        _ => from,
      }.clamp(0, count - 1).toInt();
    } else {
      next = _spatialNeighbor(count, from, action) ?? from;
    }
    if (next == from) return;

    index.value = next;
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      final geometry = wall;
      if (viewMode == GameViewMode.list) {
        _revealRow(
          listScroll,
          top: GameList.topPadding + next * GameList.rowStride,
          extent: GameList.rowHeight,
        );
      } else if (geometry != null) {
        _revealRow(
          wallScroll,
          top:
              PosterWall.topPadding +
              next ~/ geometry.columns * geometry.strideY,
          extent: geometry.cellHeight,
        );
      }
    });
  }

  /// Se navega por posición en el muro (calculada con [WallGeometry]): se
  /// elige el vecino más cercano en la dirección pedida.
  int? _spatialNeighbor(int count, int from, GamepadAction action) {
    final horizontal =
        action == GamepadAction.left || action == GamepadAction.right;
    int? fallback() => horizontal
        ? (from + (action == GamepadAction.left ? -1 : 1))
              .clamp(0, count - 1)
              .toInt()
        : null;
    return wall?.neighbor(count, from, action) ?? fallback();
  }

  /// Desplaza [controller] lo justo para que la fila [top]..[top]+[extent]
  /// quede visible. Funciona con filas aún sin construir (listas perezosas).
  void _revealRow(
    ScrollController controller, {
    required double top,
    required double extent,
  }) {
    if (!controller.hasClients) return;
    final position = controller.position;
    const margin = 24.0;
    final double target;
    if (top - margin < position.pixels) {
      target = top - margin;
    } else if (top + extent + margin >
        position.pixels + position.viewportDimension) {
      target = top + extent + margin - position.viewportDimension;
    } else {
      return;
    }
    unawaited(
      controller.animateTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      ),
    );
  }

  void dispose() {
    _disposed = true;
    index.dispose();
    wallScroll.dispose();
    listScroll.dispose();
  }
}
