import 'package:flutter/material.dart';

/// Aviso sobre el inicio con Windows.
class StartupSection extends StatelessWidget {
  const StartupSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('Inicia con Windows'),
      subtitle: Text(
        'Siempre activo: arranca oculto. Ábrelo con Alt + Espacio',
      ),
    );
  }
}
