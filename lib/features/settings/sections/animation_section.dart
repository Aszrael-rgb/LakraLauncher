import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';

/// Reducir animaciones.
class AnimationSection extends ConsumerWidget {
  const AnimationSection({super.key, required this.settings});

  final LauncherSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('ANIMACIONES'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reducir animaciones'),
          subtitle: const Text(
            'Desactiva las entradas escalonadas, la inclinación de los carteles y las transiciones.',
          ),
          value: settings.reduceMotion,
          activeThumbColor: settings.accentColor,
          onChanged: (enabled) => ref
              .read(launcherSettingsProvider.notifier)
              .setReduceMotion(enabled),
        ),
      ],
    );
  }
}
