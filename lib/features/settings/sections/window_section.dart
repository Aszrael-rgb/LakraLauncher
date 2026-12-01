import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/services/desktop_shortcut_service.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';

/// Pantalla completa y acceso directo en el escritorio.
class WindowSection extends ConsumerWidget {
  const WindowSection({super.key, required this.settings});

  final LauncherSettings settings;

  Future<void> _createDesktopShortcut(BuildContext context) async {
    if (!Platform.isWindows) return;
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      message = await const DesktopShortcutService().create()
          ? 'Acceso directo creado en el escritorio.'
          : 'No se pudo crear el acceso directo.';
    } catch (error) {
      message = 'No se pudo crear el acceso directo: $error';
    }
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('APERTURA DEL LAUNCHER'),
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Abrir en pantalla completa'),
          subtitle: Text(
            settings.fullScreen
                ? 'Se aplicará al volver a abrir Lakra; el mono seguirá en su esquina.'
                : 'Modo ventana; el mono permanece en la esquina superior derecha.',
          ),
          value: settings.fullScreen,
          activeThumbColor: settings.accentColor,
          onChanged: (enabled) => ref
              .read(launcherSettingsProvider.notifier)
              .setFullScreen(enabled),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _createDesktopShortcut(context),
          icon: const Icon(Icons.desktop_windows_outlined, size: 18),
          label: const Text('Crear acceso directo en el escritorio'),
        ),
      ],
    );
  }
}
