import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/sections/accent_section.dart';
import 'package:lakra_launcher/features/settings/sections/animation_section.dart';
import 'package:lakra_launcher/features/settings/sections/background_section.dart';
import 'package:lakra_launcher/features/settings/sections/metadata_section.dart';
import 'package:lakra_launcher/features/settings/sections/startup_section.dart';
import 'package:lakra_launcher/features/settings/sections/view_mode_section.dart';
import 'package:lakra_launcher/features/settings/sections/window_section.dart';
import 'package:lakra_launcher/theme/components/dialog_style.dart';

/// Ventana de configuración. Cada apartado está en su propio archivo dentro de
/// `sections/`; aquí solo se decide el orden y la separación.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(launcherSettingsProvider);

    return Dialog(
      backgroundColor: DialogStyle.background,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: DialogStyle.border, width: 2.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: SizedBox(
        width: 470,
        child: settings.when(
          loading: () => const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text('No se pudieron cargar los ajustes: $error'),
          ),
          data: (value) => _buildSettings(context, value),
        ),
      ),
    );
  }

  Widget _buildSettings(BuildContext context, LauncherSettings settings) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Configuración',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar configuración',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AccentSection(settings: settings),
            const SizedBox(height: 18),
            AnimationSection(settings: settings),
            const SizedBox(height: 15),
            const MetadataSection(),
            const SizedBox(height: 18),
            BackgroundSection(settings: settings),
            const SizedBox(height: 18),
            WindowSection(settings: settings),
            const SizedBox(height: 12),
            ViewModeSection(settings: settings),
            const SizedBox(height: 12),
            const StartupSection(),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Listo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
