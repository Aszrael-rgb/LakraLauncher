import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/lakra_colors.dart';
import 'paper_kit.dart';

/// Barra de ventana arriba a la derecha: minimizar, maximizar y cerrar.
/// El resto de la franja sirve para arrastrar la ventana, como una barra de
/// título normal.
class WindowTitleBar extends StatelessWidget {
  const WindowTitleBar({super.key, this.height = 34});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: DragToMoveArea(
        child: Row(
          children: const [
            Expanded(child: SizedBox.expand()),
            _WindowButton(
              tooltip: 'Minimizar',
              icon: Icons.minimize_rounded,
              action: _Action.minimize,
            ),
            _WindowButton(
              tooltip: 'Maximizar',
              icon: Icons.crop_square_rounded,
              action: _Action.maximize,
            ),
            _WindowButton(
              tooltip: 'Cerrar',
              icon: Icons.close_rounded,
              action: _Action.close,
              danger: true,
            ),
          ],
        ),
      ),
    );
  }
}

enum _Action { minimize, maximize, close }

class _WindowButton extends StatefulWidget {
  const _WindowButton({
    required this.tooltip,
    required this.icon,
    required this.action,
    this.danger = false,
  });

  final String tooltip;
  final IconData icon;
  final _Action action;
  final bool danger;

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hovered = false;

  Future<void> _run() async {
    switch (widget.action) {
      case _Action.minimize:
        await windowManager.minimize();
      case _Action.maximize:
        if (await windowManager.isMaximized()) {
          await windowManager.unmaximize();
        } else {
          await windowManager.maximize();
        }
      case _Action.close:
        await windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoverBg = widget.danger ? LakraColors.red : gritCream;
    final hoverFg = widget.danger ? Colors.white : const Color(0xFF14110B);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: _run,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 46,
            height: double.infinity,
            color: _hovered ? hoverBg : Colors.black.withValues(alpha: 0.35),
            alignment: Alignment.center,
            child: Icon(
              widget.icon,
              size: 18,
              color: _hovered ? hoverFg : gritCream,
            ),
          ),
        ),
      ),
    );
  }
}
