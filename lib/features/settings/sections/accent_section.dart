import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/widgets/accent_swatch.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';
import 'package:lakra_launcher/theme/accent_colors.dart';

/// Color de acento.
class AccentSection extends ConsumerWidget {
  const AccentSection({super.key, required this.settings});

  final LauncherSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('COLOR DE ACENTO'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            for (var index = 0; index < launcherAccentOptions.length; index++)
              AccentSwatch(
                option: launcherAccentOptions[index],
                selected: settings.accentIndex == index,
                onTap: () => ref
                    .read(launcherSettingsProvider.notifier)
                    .setAccentIndex(index),
              ),
          ],
        ),
      ],
    );
  }
}
