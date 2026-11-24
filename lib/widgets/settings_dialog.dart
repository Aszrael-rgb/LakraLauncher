import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/launcher_settings.dart';
import '../providers/launcher_settings_provider.dart';
import '../theme/lakra_colors.dart';

class SettingsDialog extends ConsumerStatefulWidget {
  const SettingsDialog({super.key});

  @override
  ConsumerState<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<SettingsDialog> {
  bool _busy = false;

  Future<void> _chooseBackground() async {
    final selection = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      dialogTitle: 'Elegir imagen de fondo',
    );
    final sourcePath = selection?.path;
    if (sourcePath == null) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(launcherSettingsProvider.notifier)
          .updateBackgroundImage(sourcePath);
    } catch (error) {
      _showError('No se pudo guardar el fondo: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearBackground() async {
    setState(() => _busy = true);
    try {
      await ref.read(launcherSettingsProvider.notifier).clearBackgroundImage();
    } catch (error) {
      _showError('No se pudo quitar el fondo: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setStartup(bool enabled) async {
    try {
      await ref
          .read(launcherSettingsProvider.notifier)
          .setLaunchAtStartup(enabled);
    } catch (error) {
      _showError('No se pudo cambiar el inicio con Windows: $error');
    }
  }

  Future<void> _chooseIntroVideo() async {
    final selection = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['mp4', 'mkv', 'avi', 'mov', 'webm'],
      dialogTitle: 'Elegir vídeo de introducción',
    );
    final sourcePath = selection?.path;
    if (sourcePath == null) return;

    try {
      await ref
          .read(launcherSettingsProvider.notifier)
          .setCustomIntroVideoPath(sourcePath);
    } catch (error) {
      _showError('No se pudo guardar el vídeo: $error');
    }
  }

  Future<void> _clearIntroVideo() async {
    try {
      await ref
          .read(launcherSettingsProvider.notifier)
          .clearCustomIntroVideoPath();
    } catch (error) {
      _showError('No se pudo quitar el vídeo personalizado: $error');
    }
  }

  Future<void> _createDesktopShortcut() async {
    if (!Platform.isWindows) return;
    final exe = Platform.resolvedExecutable;
    final script = r"""
$ErrorActionPreference = 'Stop'
$exe = $env:LAKRA_EXE
$desktop = [Environment]::GetFolderPath('Desktop')
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut((Join-Path $desktop 'Lakra Launcher.lnk'))
$link.TargetPath = $exe
$link.WorkingDirectory = Split-Path $exe
$link.IconLocation = "$exe,0"
$link.Description = 'Lakra Launcher'
$link.Save()
""";
    try {
      final result = await Process.run(
        'powershell',
        ['-NoProfile', '-NonInteractive', '-Command', script],
        environment: {'LAKRA_EXE': exe},
      );
      if (!mounted) return;
      final ok = result.exitCode == 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Acceso directo creado en el escritorio.'
                : 'No se pudo crear el acceso directo.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      _showError('No se pudo crear el acceso directo: $error');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(launcherSettingsProvider);

    return Dialog(
      backgroundColor: LakraColors.paper,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: LakraColors.ink, width: 2.5),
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
    final accent = settings.accentColor;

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
            const _SectionLabel('COLOR DE ACENTO'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                for (
                  var index = 0;
                  index < launcherAccentOptions.length;
                  index++
                )
                  _AccentSwatch(
                    option: launcherAccentOptions[index],
                    selected: settings.accentIndex == index,
                    onTap: () => ref
                        .read(launcherSettingsProvider.notifier)
                        .setAccentIndex(index),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const _SectionLabel('ARTE URBANO'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final theme in UrbanTheme.values)
                  ChoiceChip(
                    label: Text(theme.label),
                    selected: settings.urbanTheme == theme,
                    onSelected: (_) => ref
                        .read(launcherSettingsProvider.notifier)
                        .setUrbanTheme(theme),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reducir animaciones'),
              subtitle: const Text(
                'Desactiva las entradas escalonadas y el movimiento del fondo.',
              ),
              value: settings.reduceMotion,
              activeThumbColor: accent,
              onChanged: (enabled) => ref
                  .read(launcherSettingsProvider.notifier)
                  .setReduceMotion(enabled),
            ),
            const SizedBox(height: 15),
            const _SectionLabel('CARÁTULAS Y METADATOS'),
            const SizedBox(height: 6),
            Text(
              'Lakra busca automáticamente el nombre y la carátula oficial '
              'en Steam Store. No necesitas configurar claves.',
              style: TextStyle(
                color: LakraColors.inkSoft,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            const _SectionLabel('IMAGEN DE FONDO'),
            const SizedBox(height: 8),
            Row(
              children: [
                if (settings.backgroundPath case final path?) ...[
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
                    color: LakraColors.inkSoft,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    settings.backgroundPath == null
                        ? 'Sin imagen seleccionada'
                        : 'Fondo personalizado',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: LakraColors.ink,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Elegir o cambiar imagen',
                  onPressed: _busy ? null : _chooseBackground,
                  icon: Icon(
                    settings.backgroundPath == null
                        ? Icons.add_photo_alternate_outlined
                        : Icons.edit_outlined,
                  ),
                ),
                if (settings.backgroundPath != null)
                  IconButton(
                    tooltip: 'Quitar imagen de fondo',
                    onPressed: _busy ? null : _clearBackground,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const _SectionLabel('VÍDEO DE INTRODUCCIÓN'),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Vídeo intro al encender'),
              subtitle: const Text(
                'Se reproduce una vez por sesión la primera vez que abres Lakra.',
              ),
              value: settings.playIntroVideo,
              activeThumbColor: accent,
              onChanged: (enabled) => ref
                  .read(launcherSettingsProvider.notifier)
                  .setPlayIntroVideo(enabled),
            ),
            if (settings.playIntroVideo) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.video_library_outlined,
                    color: LakraColors.inkSoft,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      settings.customIntroVideoPath == null
                          ? 'Vídeo predeterminado'
                          : 'Vídeo personalizado',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: LakraColors.ink,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Elegir vídeo personalizado (.mp4)',
                    onPressed: _busy ? null : _chooseIntroVideo,
                    icon: Icon(
                      settings.customIntroVideoPath == null
                          ? Icons.add_circle_outline_rounded
                          : Icons.edit_outlined,
                    ),
                  ),
                  if (settings.customIntroVideoPath != null)
                    IconButton(
                      tooltip: 'Usar vídeo predeterminado',
                      onPressed: _busy ? null : _clearIntroVideo,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            const _SectionLabel('APERTURA DEL LAUNCHER'),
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
              activeThumbColor: accent,
              onChanged: (enabled) => ref
                  .read(launcherSettingsProvider.notifier)
                  .setFullScreen(enabled),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _createDesktopShortcut,
              icon: const Icon(Icons.desktop_windows_outlined, size: 18),
              label: const Text('Crear acceso directo en el escritorio'),
            ),
            const SizedBox(height: 12),
            const _SectionLabel('VISUALIZACIÓN DE JUEGOS'),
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
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Iniciar con Windows'),
              subtitle: const Text('La app abrirá oculta en la bandeja'),
              value: settings.launchAtStartup,
              activeThumbColor: accent,
              onChanged: _setStartup,
            ),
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

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AccentOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: option.name,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: option.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? LakraColors.ink : Colors.transparent,
              width: 2,
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, size: 17, color: Colors.black87)
              : null,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: LakraColors.inkSoft,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}
