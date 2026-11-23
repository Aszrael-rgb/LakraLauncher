import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../services/intro_video_preloader.dart';

class IntroVideoWidget extends StatefulWidget {
  const IntroVideoWidget({
    super.key,
    required this.onFinished,
    this.customVideoPath,
  });

  final VoidCallback onFinished;
  final String? customVideoPath;

  @override
  State<IntroVideoWidget> createState() => _IntroVideoWidgetState();
}

class _IntroVideoWidgetState extends State<IntroVideoWidget> {
  VideoPlayerController? _controller;
  VoidCallback? _controllerListener;
  bool _initialized = false;
  bool _hasEnded = false;

  @override
  void initState() {
    super.initState();
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    final controller = await IntroVideoPreloader.instance.play(
      customVideoPath: widget.customVideoPath,
    );
    if (!mounted || _hasEnded) return;
    if (controller == null) {
      _finish();
      return;
    }

    _controller = controller;
    _attachListener(controller);
    setState(() => _initialized = true);
  }

  void _attachListener(VideoPlayerController controller) {
    _controllerListener = () {
      if (!mounted || _hasEnded) return;
      final value = controller.value;
      if (value.isInitialized &&
          value.position >= value.duration &&
          value.duration > Duration.zero) {
        _finish();
      }
    };
    controller.addListener(_controllerListener!);
  }

  void _finish() {
    if (_hasEnded) return;
    _hasEnded = true;
    IntroVideoPreloader.instance.pause();
    widget.onFinished();
  }

  @override
  void dispose() {
    final listener = _controllerListener;
    if (listener != null) _controller?.removeListener(listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final accentColor = Theme.of(context).colorScheme.primary;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _finish,
        const SingleActivator(LogicalKeyboardKey.space): _finish,
      },
      child: Focus(
        autofocus: true,
        child: GestureDetector(
          onTap: _finish,
          child: Scaffold(
            backgroundColor: const Color(0xFF0C0E0D),
            body: Stack(
              fit: StackFit.expand,
              children: [
                if (_initialized &&
                    controller != null &&
                    controller.value.isInitialized)
                  Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    ),
                  )
                else
                  const _LoadingBar(),
                Positioned(
                  right: 24,
                  bottom: 24,
                  child: OutlinedButton.icon(
                    onPressed: _finish,
                    icon: const Icon(Icons.skip_next_rounded, size: 18),
                    label: const Text('SALTAR INTRO (ESC)'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(
                        color: accentColor.withValues(alpha: 0.45),
                      ),
                      backgroundColor: Colors.black.withValues(alpha: 0.6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingBar extends StatefulWidget {
  const _LoadingBar();

  @override
  State<_LoadingBar> createState() => _LoadingBarState();
}

class _LoadingBarState extends State<_LoadingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, _) => LinearProgressIndicator(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: _anim.value * 0.7 + 0.3),
            backgroundColor: Colors.transparent,
            minHeight: 2,
          ),
        ),
      ),
    );
  }
}
