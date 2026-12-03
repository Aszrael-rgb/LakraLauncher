import 'package:flutter/material.dart';
import 'package:lakra_launcher/app/launch_options.dart';

import 'package:lakra_launcher/features/big_picture/widgets/big_picture_pill.dart';
import 'package:lakra_launcher/shared/widgets/label_strip.dart';
import 'package:lakra_launcher/shared/widgets/stencil_text.dart';
import 'package:lakra_launcher/shared/widgets/sticker.dart';
import 'package:lakra_launcher/theme/components/big_picture_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Rótulo, pestañas activas y reloj.
class BigPictureTopBar extends StatelessWidget {
  const BigPictureTopBar({
    super.key,
    required this.query,
    required this.favoritesOnly,
    required this.now,
    required this.count,
    required this.onDownloads,
  });

  final String query;
  final bool favoritesOnly;
  final DateTime now;
  final int count;
  final VoidCallback onDownloads;

  @override
  Widget build(BuildContext context) {
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 22, 36, 0),
      child: Row(
        children: [
          Transform.rotate(
            angle: -0.03,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
              color: BigPictureStyle.badgeBackground,
              child: const StencilText(
                'BIG PICTURE',
                size: 24,
                color: BigPictureStyle.badgeText,
                letterSpacing: 3,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  BigPicturePill(label: 'Biblioteca', selected: !favoritesOnly),
                  const SizedBox(width: 10),
                  BigPicturePill(label: 'Favoritos', selected: favoritesOnly),
                  if (query.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    LabelStrip('“$query” · $count', angle: -0.02),
                  ],
                ],
              ),
            ),
          ),
          if (LaunchOptions.isPortable)
            Transform.rotate(
              angle: 0.04,
              child: IconButton(
                tooltip: 'Gestor de descargas',
                onPressed: onDownloads,
                icon: const Icon(
                  Icons.download_for_offline_rounded,
                  color: BigPictureStyle.badgeText,
                ),
              ),
            ),
          Transform.rotate(
            angle: 0.04,
            child: Sticker(
              fill: BigPictureStyle.clockSticker,
              radius: 3,
              child: Text(
                time,
                style: const TextStyle(
                  fontFamily: LakraFonts.poster,
                  fontSize: 22,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
