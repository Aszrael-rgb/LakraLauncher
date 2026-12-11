import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/widgets/empty_state.dart';

/// Aviso cuando la galería está vacía.
class EmptyBoard extends StatelessWidget {
  const EmptyBoard({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.sports_esports_outlined,
    title: title,
    detail: 'Añade juegos desde la biblioteca para verlos aquí.',
  );
}
