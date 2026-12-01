import 'package:flutter/material.dart';

/// Pide la URL de un feed JSON. Devuelve `null` si se cancela.
Future<String?> showFeedUrlDialog(BuildContext context, String initialUrl) {
  return showDialog<String>(
    context: context,
    builder: (_) => _FeedUrlDialog(initialUrl: initialUrl),
  );
}

class _FeedUrlDialog extends StatefulWidget {
  const _FeedUrlDialog({required this.initialUrl});

  final String initialUrl;

  @override
  State<_FeedUrlDialog> createState() => _FeedUrlDialogState();
}

class _FeedUrlDialogState extends State<_FeedUrlDialog> {
  late final _url = TextEditingController(text: widget.initialUrl);

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('URL del feed JSON'),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _url,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'https://ejemplo.com/catalogo.json',
            helperText: 'Solo HTTPS. Formato: [{title, url, coverUrl?}]',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _url.text),
          child: const Text('Usar'),
        ),
      ],
    );
  }
}
