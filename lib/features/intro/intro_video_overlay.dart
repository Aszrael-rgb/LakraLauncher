import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/theme/components/intro_style.dart';

/// Intro del mono que se ve al abrir Lakra. Se puede saltar con Esc, Espacio, Intro, un clic o el mando.
///
/// El reproductor existe solo mientras dura la intro: al terminar o saltarla
/// se libera, así el launcher no se queda con un decodificador en memoria.
class IntroVideoOverlay extends StatefulWidget {
  const IntroVideoOverlay({super.key, required this.onFinished});

  static const asset = 'assets/videos/lakra_intro.mp4';

  final VoidCallback onFinished;

  @override
  State<IntroVideoOverlay> createState() => _IntroVideoOverlayState();
}

class _IntroVideoOverlayState extends State<IntroVideoOverlay> {
  static const _fadeOut = Duration(milliseconds: 350);

  VideoPlayerController? _controller;
  bool _ready = false;
  bool _finishing = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    GamepadInput.register(this, (action) {
      if (action == GamepadAction.accept || action == GamepadAction.back) {
        _finish();
      }
      // Mientras dura la intro, el mando no llega a la pantalla de debajo.
      return true;
    });
    unawaited(_start());
  }

  Future<void> _start() async {
    final controller = VideoPlayerController.asset(IntroVideoOverlay.asset);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || _finishing) return;
      controller.addListener(_onTick);
      await controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      debugPrint('[IntroVideoOverlay] no se pudo reproducir la intro: $error');
      _complete();
    }
  }

  void _onTick() {
    final value = _controller?.value;
    if (value == null || !value.isInitialized) return;
    if (value.hasError ||
        (value.duration > Duration.zero && value.position >= value.duration)) {
      _finish();
    }
  }

  /// Funde a la pantalla principal y libera el vídeo.
  void _finish() {
    if (_finishing) return;
    _finishing = true;
    _controller?.removeListener(_onTick);
    unawaited(_controller?.pause());
    if (mounted) setState(() {});
    Timer(_fadeOut, _complete);
  }

  void _complete() {
    if (_finished) return;
    _finished = true;
    _finishing = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    GamepadInput.unregister(this);
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onTick);
    unawaited(controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _finish,
        const SingleActivator(LogicalKeyboardKey.space): _finish,
        const SingleActivator(LogicalKeyboardKey.enter): _finish,
      },
      child: Focus(
        autofocus: true,
        child: GestureDetector(
          onTap: _finish,
          behavior: HitTestBehavior.opaque,
          child: AnimatedOpacity(
            opacity: _finishing ? 0 : 1,
            duration: _fadeOut,
            curve: Curves.easeOut,
            child: ColoredBox(
              color: IntroStyle.background,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_ready && controller != null)
                    Center(
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  const Positioned(
                    right: 24,
                    bottom: 20,
                    child: Text(
                      'ESC PARA SALTAR',
                      style: TextStyle(
                        color: IntroStyle.skipHint,
                        fontSize: 12,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
