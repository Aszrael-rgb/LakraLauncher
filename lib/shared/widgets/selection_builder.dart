import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Reconstruye su contenido solo cuando este elemento entra o sale de la
/// selección, no cada vez que la selección cambia.
///
/// Así, pasar el cursor por el muro redibuja el cartel que se deja y el que se
/// enfoca, en lugar de toda la página.
class SelectionBuilder extends StatefulWidget {
  const SelectionBuilder({
    super.key,
    required this.selection,
    required this.selects,
    required this.builder,
  });

  final ValueListenable<int> selection;

  /// Si el índice seleccionado corresponde a este elemento.
  final bool Function(int selectedIndex) selects;

  final Widget Function(BuildContext context, bool selected) builder;

  @override
  State<SelectionBuilder> createState() => _SelectionBuilderState();
}

class _SelectionBuilderState extends State<SelectionBuilder> {
  late bool _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selects(widget.selection.value);
    widget.selection.addListener(_onSelection);
  }

  @override
  void didUpdateWidget(SelectionBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection != widget.selection) {
      oldWidget.selection.removeListener(_onSelection);
      widget.selection.addListener(_onSelection);
    }
    _selected = widget.selects(widget.selection.value);
  }

  void _onSelection() {
    final selected = widget.selects(widget.selection.value);
    if (selected != _selected) setState(() => _selected = selected);
  }

  @override
  void dispose() {
    widget.selection.removeListener(_onSelection);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _selected);
}
