import 'package:flutter/material.dart';

/// Pregunta qué se va a añadir. `true` para un juego de emulador, `false` para
/// uno normal y `null` si se cierra sin elegir.
Future<bool?> showAddGameDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Añadir juego'),
      content: const Text('¿Qué tipo de juego quieres añadir?'),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.pop(dialogContext, false),
          icon: const Icon(Icons.sports_esports_outlined),
          label: const Text('Juego normal'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogContext, true),
          icon: const Icon(Icons.gamepad_rounded),
          label: const Text('Juego de emulador'),
        ),
      ],
    ),
  );
}
