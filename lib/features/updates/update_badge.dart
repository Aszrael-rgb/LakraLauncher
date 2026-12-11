import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/updates/launcher_update_service.dart';
import 'package:lakra_launcher/shared/ambient/ambient_state.dart';

/// Servicio de actualizaciones compartido por la pantalla principal (que lo
/// consulta) y los botones del gestor (que muestran el aviso).
final launcherUpdateServiceProvider = Provider<LauncherUpdateService>((ref) {
  final service = LauncherUpdateService();
  ref.onDispose(service.close);
  return service;
});

/// Punto sobre el icono del gestor de actualizaciones cuando hay una versión
/// nueva, para verlo de un vistazo sin abrir el gestor.
class UpdateBadge extends ConsumerWidget {
  const UpdateBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(launcherUpdateServiceProvider);
    final pulse = ref.watch(ambientMotionProvider);
    return ValueListenableBuilder<LauncherRelease?>(
      valueListenable: service.available,
      child: child,
      builder: (context, release, child) {
        if (release == null) return child!;
        final scheme = Theme.of(context).colorScheme;
        return Tooltip(
          message: 'Lakra Launcher ${release.version} disponible',
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned(
                top: 2,
                right: 2,
                child: IgnorePointer(
                  child: _PulsingDot(
                    pulse: pulse,
                    color: scheme.primary,
                    border: scheme.surface,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({
    required this.pulse,
    required this.color,
    required this.border,
  });
  final bool pulse;
  final Color color;
  final Color border;
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_PulsingDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulse != widget.pulse) _sync();
  }

  // Late solo con la ventana a la vista y sin "reducir animaciones"; si no,
  // queda fijo y no gasta CPU.
  void _sync() {
    if (widget.pulse) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween<double>(
      begin: 0.8,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
    child: Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        color: widget.color,
        shape: BoxShape.circle,
        border: Border.all(color: widget.border, width: 2),
      ),
    ),
  );
}
