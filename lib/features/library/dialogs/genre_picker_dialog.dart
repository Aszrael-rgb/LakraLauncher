import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/library/providers/library_providers.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';
import 'package:lakra_launcher/shared/widgets/gamepad_keyboard.dart';
import 'package:lakra_launcher/theme/components/dialog_style.dart';

/// Elegir el género por el que filtrar la biblioteca; se maneja con ratón,
/// teclado o mando.
Future<void> showGenrePicker(
  BuildContext context, {
  required List<String> tags,
  required String selectedTag,
  required Color accent,
}) async {
  final gamepadOwner = Object();
  try {
    await showDialog<void>(
      context: context,
      builder: (_) => _GenrePickerDialog(
        tags: tags,
        selectedTag: selectedTag,
        accent: accent,
        gamepadOwner: gamepadOwner,
      ),
    );
  } finally {
    // Ya, sin esperar a que termine la animación de cierre.
    GamepadInput.unregister(gamepadOwner);
  }
}

class _GenrePickerDialog extends ConsumerStatefulWidget {
  const _GenrePickerDialog({
    required this.tags,
    required this.selectedTag,
    required this.accent,
    required this.gamepadOwner,
  });

  final List<String> tags;
  final String selectedTag;
  final Color accent;
  final Object gamepadOwner;

  @override
  ConsumerState<_GenrePickerDialog> createState() => _GenrePickerDialogState();
}

class _GenrePickerDialogState extends ConsumerState<_GenrePickerDialog> {
  final _search = TextEditingController();
  late final List<String> _options = [
    'All',
    ...widget.tags.where((tag) => tag != 'All'),
  ];
  late int _selected = _options
      .indexOf(widget.selectedTag)
      .clamp(0, _options.length - 1)
      .toInt();

  List<String> get _matches {
    final query = _search.text.trim().toLowerCase();
    return _options.where((tag) => tag.toLowerCase().contains(query)).toList();
  }

  @override
  void initState() {
    super.initState();
    GamepadInput.register(widget.gamepadOwner, _handleGamepad);
  }

  @override
  void dispose() {
    GamepadInput.unregister(widget.gamepadOwner);
    _search.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool _handleGamepad(GamepadAction action) {
    final matches = _matches;
    if (action == GamepadAction.keyboard) {
      unawaited(_openKeyboard());
    } else if (action == GamepadAction.back) {
      Navigator.of(context).maybePop();
    } else if (action == GamepadAction.up || action == GamepadAction.left) {
      _step(matches, -1);
    } else if (action == GamepadAction.down || action == GamepadAction.right) {
      _step(matches, 1);
    } else if (action == GamepadAction.accept && matches.isNotEmpty) {
      ref.read(selectedTagProvider.notifier).state =
          matches[_selected.clamp(0, matches.length - 1).toInt()];
      Navigator.of(context).maybePop();
    }
    return true;
  }

  void _step(List<String> matches, int delta) {
    if (matches.isEmpty) return;
    setState(() {
      _selected = (_selected + delta).clamp(0, matches.length - 1).toInt();
    });
  }

  Future<void> _openKeyboard() => showGamepadKeyboard(
    context,
    controller: _search,
    accent: widget.accent,
    onChanged: (_) => _refresh(),
  );

  void _choose(String tag) {
    ref.read(selectedTagProvider.notifier).state = tag;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    final highlighted = matches.isEmpty
        ? null
        : matches[_selected.clamp(0, matches.length - 1)];
    final grouped = <String, List<String>>{};
    for (final tag in matches.where((tag) => tag != 'All')) {
      final initial = tag.substring(0, 1).toUpperCase();
      grouped.putIfAbsent(initial, () => []).add(tag);
    }

    return Dialog(
      backgroundColor: DialogStyle.background,
      child: SizedBox(
        width: 440,
        height: 520,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Elegir género',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar géneros',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              _searchField(),
              const SizedBox(height: 8),
              Expanded(
                child: matches.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay géneros que coincidan.',
                          style: TextStyle(color: DialogStyle.hint),
                        ),
                      )
                    : ListView(
                        children: [
                          if (matches.contains('All'))
                            _option('All', highlighted),
                          for (final entry in grouped.entries) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 3),
                              child: Text(
                                entry.key,
                                style: TextStyle(
                                  color: widget.accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            for (final tag in entry.value)
                              _option(tag, highlighted),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _search,
      autofocus: true,
      onChanged: (_) => _refresh(),
      decoration: InputDecoration(
        hintText: 'Buscar entre ${widget.tags.length} géneros',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          tooltip: 'Abrir teclado en pantalla (X)',
          onPressed: _openKeyboard,
          icon: const Icon(Icons.keyboard_alt_outlined),
        ),
        isDense: true,
        filled: true,
        fillColor: DialogStyle.field,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
      ),
    );
  }

  Widget _option(String tag, String? highlighted) {
    final selected = highlighted == tag;
    return ListTile(
      dense: true,
      selected: selected,
      leading: Icon(
        tag == 'All' ? Icons.apps_rounded : Icons.sell_outlined,
        size: 17,
        color: selected ? DialogStyle.highlight : DialogStyle.hint,
      ),
      title: Text(tag == 'All' ? 'Todos los géneros' : tag),
      trailing: selected
          ? const Icon(
              Icons.check_rounded,
              size: 18,
              color: DialogStyle.highlight,
            )
          : null,
      onTap: () => _choose(tag),
    );
  }
}
