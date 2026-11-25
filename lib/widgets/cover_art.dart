import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/game.dart';

/// Proveedor de imagen de la portada de [game] (archivo propio o URL).
ImageProvider? coverProviderFor(Game game, {int cacheWidth = 420}) {
  final ImageProvider? base = game.coverPath != null
      ? FileImage(File(game.coverPath!))
      : game.automaticCoverUrl != null
      ? NetworkImage(game.automaticCoverUrl!)
      : null;
  return base == null ? null : ResizeImage(base, width: cacheWidth);
}

/// Portada siempre centrada y completa dentro de su marco.
///
/// Si la imagen tiene proporción de póster (2:3) se rellena el marco; si es
/// más ancha o más alta se muestra entera, centrada, sobre una copia
/// desenfocada de sí misma, en lugar de recortarla.
class CoverArt extends StatefulWidget {
  const CoverArt({
    super.key,
    required this.image,
    required this.fallback,
    this.targetAspect = 2 / 3,
  });

  final ImageProvider image;
  final Widget fallback;
  final double targetAspect;

  @override
  State<CoverArt> createState() => _CoverArtState();
}

class _CoverArtState extends State<CoverArt> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageProvider? _resolvedImage;
  double? _aspect;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Solo se vuelve a resolver si cambia la imagen: cualquier cambio de
    // dependencias (tema, MediaQuery…) reiniciaba la carga y parpadeaba.
    if (_resolvedImage != widget.image) _resolve();
  }

  @override
  void didUpdateWidget(CoverArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _resolve();
  }

  void _resolve() {
    _detach();
    _aspect = null;
    _failed = false;
    _resolvedImage = widget.image;
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    _listener = ImageStreamListener(
      (info, _) {
        final aspect = info.image.width / info.image.height;
        if (mounted) setState(() => _aspect = aspect);
      },
      onError: (_, _) {
        if (mounted) setState(() => _failed = true);
      },
    );
    stream.addListener(_listener!);
    _stream = stream;
  }

  void _detach() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _listener = null;
    _stream = null;
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _aspect;
    if (_failed || aspect == null) return widget.fallback;

    final fits = (aspect - widget.targetAspect).abs() < 0.09;
    if (fits) {
      return Image(
        image: widget.image,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        filterQuality: FilterQuality.medium,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Image(
            image: widget.image,
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: 0.35),
            colorBlendMode: BlendMode.darken,
          ),
        ),
        Center(
          child: Image(
            image: widget.image,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ],
    );
  }
}
