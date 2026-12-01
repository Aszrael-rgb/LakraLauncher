import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/marker_text.dart';
import 'package:lakra_launcher/shared/widgets/paper_sheet.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/shared/widgets/sticker_button.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';

/// Pegatina que se muestra mientras llega el catálogo.
class StoreLoading extends StatelessWidget {
  const StoreLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Sticker(
        fill: StoreStyle.loadingSticker,
        angle: -0.04,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: StoreStyle.spinner,
              ),
            ),
            SizedBox(width: 10),
            StencilText('ABRIENDO LA TIENDA…', size: 18),
          ],
        ),
      ),
    );
  }
}

/// Aviso de error o de búsqueda sin resultados.
class StoreMessage extends StatelessWidget {
  const StoreMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: PaperSheet(
            seed: 'store-msg',
            angle: -0.02,
            padding: const EdgeInsets.fromLTRB(26, 22, 26, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 36, color: StoreStyle.messageIcon),
                const SizedBox(height: 8),
                StencilText(title, size: 24, align: TextAlign.center),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: MarkerText(detail, size: 15, align: TextAlign.center),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  StickerButton(
                    tooltip: 'Reintentar',
                    label: 'REINTENTAR',
                    onPressed: onRetry,
                    fill: StoreStyle.retryButton,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
