import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/settings_style.dart';

/// Título de un apartado de Configuración.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: SettingsStyle.sectionLabel,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}
