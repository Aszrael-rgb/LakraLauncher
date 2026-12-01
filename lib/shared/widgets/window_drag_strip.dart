import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// Franja superior para arrastrar el popup. No usa `DragToMoveArea` porque ese
/// widget maximiza la ventana con doble clic.
class WindowDragStrip extends StatelessWidget {
  const WindowDragStrip({super.key, this.height = 16});

  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => windowManager.startDragging(),
      child: SizedBox(width: double.infinity, height: height),
    );
  }
}
