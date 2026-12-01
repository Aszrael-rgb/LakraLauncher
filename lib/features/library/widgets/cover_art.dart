import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/theme/components/poster_style.dart';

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
  /// Ancho del fondo desenfocado. Es pequeño porque al ampliarlo no se nota.
  static const _backdropWidth = 96;

  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageProvider? _resolvedImage;
  double? _aspect;

  /// Fondo desenfocado, calculado una sola vez al cargar la imagen: un filtro
  /// en vivo se recalcularía en cada fotograma de las animaciones del cartel.
  ui.Image? _backdrop;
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
    if (oldWidget.image != widget.image ||
        oldWidget.targetAspect != widget.targetAspect) {
      _resolve();
    }
  }

  void _resolve() {
    _detach();
    _aspect = null;
    _failed = false;
    _disposeBackdrop();
    _resolvedImage = widget.image;
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    _listener = ImageStreamListener(
      (info, _) {
        if (!mounted) {
          info.dispose();
          return;
        }
        final aspect = info.image.width / info.image.height;
        if (!_fits(aspect)) _backdrop ??= _renderBackdrop(info.image);
        info.dispose();
        setState(() => _aspect = aspect);
      },
      onError: (_, _) {
        if (mounted) setState(() => _failed = true);
      },
    );
    stream.addListener(_listener!);
    _stream = stream;
  }

  bool _fits(double aspect) => (aspect - widget.targetAspect).abs() < 0.09;

  /// Recorta [source] al formato del marco, la desenfoca y la oscurece.
  ui.Image _renderBackdrop(ui.Image source) {
    final height = (_backdropWidth / widget.targetAspect).round();
    final bounds = Rect.fromLTWH(
      0,
      0,
      _backdropWidth.toDouble(),
      height.toDouble(),
    );
    final sourceSize = Size(source.width.toDouble(), source.height.toDouble());
    final crop = Alignment.center.inscribe(
      applyBoxFit(BoxFit.cover, sourceSize, bounds.size).source,
      Offset.zero & sourceSize,
    );
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawImageRect(
        source,
        crop,
        bounds,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: 8,
            sigmaY: 8,
            tileMode: TileMode.clamp,
          ),
      )
      ..drawRect(
        bounds,
        Paint()..color = PosterStyle.backdropDim.withValues(alpha: 0.35),
      );
    final picture = recorder.endRecording();
    final backdrop = picture.toImageSync(_backdropWidth, height);
    picture.dispose();
    return backdrop;
  }

  void _detach() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _listener = null;
    _stream = null;
  }

  void _disposeBackdrop() {
    _backdrop?.dispose();
    _backdrop = null;
  }

  @override
  void dispose() {
    _detach();
    _disposeBackdrop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _aspect;
    if (_failed || aspect == null) return widget.fallback;

    if (_fits(aspect)) {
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
        RawImage(
          image: _backdrop,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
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
