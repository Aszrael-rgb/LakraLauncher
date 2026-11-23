import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// Pre-initializes and owns the intro video controller for reuse.
class IntroVideoPreloader {
  IntroVideoPreloader._();

  static final IntroVideoPreloader instance = IntroVideoPreloader._();

  VideoPlayerController? _controller;
  String? _loadedPath; // null = bundled asset
  Future<void>? _initialization;

  /// Prepares [customVideoPath], or the bundled intro when it is unavailable.
  /// Requests for different videos are serialized to avoid returning a
  /// controller for the wrong source.
  Future<void> warmUp({String? customVideoPath}) async {
    final source = _sourceFor(customVideoPath);
    while (true) {
      final controller = _controller;
      if (controller != null &&
          controller.value.isInitialized &&
          _loadedPath == source) {
        return;
      }

      final pending = _initialization;
      if (pending != null) {
        await pending;
        continue;
      }

      final initialization = _initialize(source);
      _initialization = initialization;
      try {
        await initialization;
      } finally {
        if (identical(_initialization, initialization)) {
          _initialization = null;
        }
      }
      return;
    }
  }

  /// Starts the requested, pre-initialized video from the beginning.
  Future<VideoPlayerController?> play({String? customVideoPath}) async {
    try {
      await warmUp(customVideoPath: customVideoPath);
      final controller = _controller;
      if (controller == null || !controller.value.isInitialized) return null;
      await controller.seekTo(Duration.zero);
      await controller.play();
      return controller;
    } catch (error) {
      debugPrint('[IntroVideoPreloader] fallo al reproducir: $error');
      return null;
    }
  }

  Future<void> pause() async {
    try {
      await _controller?.pause();
    } catch (_) {}
  }

  bool get isReady => _controller != null && _controller!.value.isInitialized;

  Future<void> dispose() async {
    final pending = _initialization;
    if (pending != null) await pending;
    await _disposeController();
  }

  Future<void> _initialize(String? source) async {
    await _disposeController();
    final controller = _buildController(source);
    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.seekTo(Duration.zero);
      _controller = controller;
      _loadedPath = source;
      debugPrint('[IntroVideoPreloader] vídeo precargado: listo.');
    } catch (error) {
      await controller.dispose();
      debugPrint('[IntroVideoPreloader] fallo al precargar vídeo: $error');
      rethrow;
    }
  }

  Future<void> _disposeController() async {
    final controller = _controller;
    _controller = null;
    _loadedPath = null;
    try {
      await controller?.dispose();
    } catch (_) {}
  }

  String? _sourceFor(String? customVideoPath) {
    if (customVideoPath != null && File(customVideoPath).existsSync()) {
      return customVideoPath;
    }
    return null;
  }

  VideoPlayerController _buildController(String? source) {
    if (source != null) return VideoPlayerController.file(File(source));
    return VideoPlayerController.asset('assets/videos/lakra_intro.mp4');
  }
}
