import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';
import 'package:lakra_launcher/shared/utils/image_files.dart';
import 'package:lakra_launcher/theme/components/settings_style.dart';

/// Imagen de fondo sobre el ladrillo.
class BackgroundSection extends ConsumerStatefulWidget {
  const BackgroundSection({super.key, required this.settings});

  final LauncherSettings settings;

  @override
  ConsumerState<BackgroundSection> createState() => _BackgroundSectionState();
}

class _BackgroundSectionState extends ConsumerState<BackgroundSection> {
  bool _busy = false;

  Future<void> _chooseBackground() async {
    final selection = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: supportedImageExtensions,
      dialogTitle: 'Elegir imagen de fondo',
      // Con dueño, el diálogo queda por delante del popup.
      windowsOptions: const WindowsOptions(lockParentWindow: true),
    );
    final sourcePath = selection?.path;
    if (sourcePath == null) return;

    await _run(
      () => ref
          .read(launcherSettingsProvider.notifier)
          .updateBackgroundImage(sourcePath),
      failure: 'No se pudo guardar el fondo',
    );
  }

  Future<void> _clearBackground() => _run(
    () => ref.read(launcherSettingsProvider.notifier).clearBackgroundImage(),
    failure: 'No se pudo quitar el fondo',
  );

  /// Ejecuta [task] con los botones desactivados y avisa si falla.
  Future<void> _run(
    Future<void> Function() task, {
    required String failure,
  }) async {
    setState(() => _busy = true);
    try {
      await task();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$failure: $error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.settings.backgroundPath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('IMAGEN DE FONDO'),
        const SizedBox(height: 8),
        Row(
          children: [
            if (path != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.file(
                  File(path),
                  width: 76,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(
                    width: 76,
                    height: 48,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ] else ...[
              const Icon(
                Icons.wallpaper_rounded,
                color: SettingsStyle.secondaryText,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                path == null
                    ? 'Sin imagen seleccionada'
                    : 'Fondo personalizado',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: SettingsStyle.text, fontSize: 12),
              ),
            ),
            IconButton(
              tooltip: 'Elegir o cambiar imagen',
              onPressed: _busy ? null : _chooseBackground,
              icon: Icon(
                path == null
                    ? Icons.add_photo_alternate_outlined
                    : Icons.edit_outlined,
              ),
            ),
            if (path != null)
              IconButton(
                tooltip: 'Quitar imagen de fondo',
                onPressed: _busy ? null : _clearBackground,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
      ],
    );
  }
}
