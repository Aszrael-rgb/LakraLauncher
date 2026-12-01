import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';

/// Cuadrícula o lista.
class ViewModeSection extends ConsumerWidget {
  const ViewModeSection({super.key, required this.settings});

  final LauncherSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = settings.accentColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('VISUALIZACIÓN DE JUEGOS'),
        const SizedBox(height: 9),
        SegmentedButton<GameViewMode>(
          segments: const [
            ButtonSegment(
              value: GameViewMode.grid,
              icon: Icon(Icons.grid_view_rounded),
              label: Text('Cuadrícula'),
            ),
            ButtonSegment(
              value: GameViewMode.list,
              icon: Icon(Icons.view_list_rounded),
              label: Text('Lista'),
            ),
          ],
          selected: {settings.viewMode},
          onSelectionChanged: (selection) => ref
              .read(launcherSettingsProvider.notifier)
              .setViewMode(selection.first),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: accent.withValues(alpha: 0.18),
            selectedForegroundColor: accent,
          ),
        ),
      ],
    );
  }
}
