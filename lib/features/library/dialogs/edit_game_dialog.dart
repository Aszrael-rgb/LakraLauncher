import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/library/actions/library_actions.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/shared/utils/image_files.dart';
import 'package:lakra_launcher/theme/components/dialog_style.dart';

/// Cambiar el nombre y la portada de un juego.
class EditGameDialog extends StatefulWidget {
  const EditGameDialog({super.key, required this.game, required this.actions});

  final Game game;
  final LibraryActions actions;

  @override
  State<EditGameDialog> createState() => _EditGameDialogState();
}

class _EditGameDialogState extends State<EditGameDialog> {
  late final _name = TextEditingController(text: widget.game.displayName);

  Game get _game => widget.game;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _chooseCover() async {
    final selection = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: supportedImageExtensions,
      dialogTitle: 'Elegir portada',
      // Con dueño, el diálogo queda por delante del popup.
      windowsOptions: const WindowsOptions(lockParentWindow: true),
    );
    final path = selection?.path;
    if (path == null) return;
    try {
      await widget.actions.setCover(_game, path);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la portada: $error')),
        );
      }
    }
  }

  Future<void> _removeCover() async {
    await widget.actions.clearCover(_game);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _save() async {
    final displayName = _name.text.trim();
    await widget.actions.rename(_game, displayName);
    if (mounted) Navigator.pop(context);
    if (_game.platform == GamePlatform.emulator && displayName.isNotEmpty) {
      await widget.actions.fetchSteamMetadata(_game, title: displayName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Personalizar ${_game.displayName}'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nombre en el launcher',
              ),
            ),
            const SizedBox(height: 12),
            ..._preview(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => unawaited(
                    widget.actions.fetchSteamMetadata(
                      _game,
                      title: _name.text,
                      showFailure: true,
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('Buscar carátula en Steam'),
                ),
                OutlinedButton.icon(
                  onPressed: _chooseCover,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Elegir portada'),
                ),
                if (_game.coverPath != null)
                  TextButton(
                    onPressed: _removeCover,
                    child: const Text('Quitar portada'),
                  ),
              ],
            ),
            if (_game.platform == GamePlatform.steam)
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Steam carga automáticamente su portada cuando está disponible.',
                  style: TextStyle(fontSize: 11, color: DialogStyle.hint),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }

  /// Portada actual del juego, si tiene alguna.
  List<Widget> _preview() {
    final Image image;
    if (_game.coverPath != null) {
      image = Image.file(
        File(_game.coverPath!),
        height: 150,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 40,
          child: Text('No se pudo cargar la portada'),
        ),
      );
    } else if (_game.automaticCoverUrl != null) {
      image = Image.network(
        _game.automaticCoverUrl!,
        height: 150,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 40,
          child: Text('Portada automática no disponible'),
        ),
      );
    } else {
      return const [];
    }
    return [ClipRRect(borderRadius: BorderRadius.circular(8), child: image)];
  }
}
