import 'package:flutter/material.dart';

import 'package:lakra_launcher/features/settings/widgets/section_label.dart';
import 'package:lakra_launcher/theme/components/settings_style.dart';

/// Explicación sobre carátulas y metadatos.
class MetadataSection extends StatelessWidget {
  const MetadataSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel('CARÁTULAS Y METADATOS'),
        SizedBox(height: 6),
        Text(
          'Lakra busca automáticamente el nombre y la carátula oficial '
          'en Steam Store. No necesitas configurar claves.',
          style: TextStyle(
            color: SettingsStyle.secondaryText,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
