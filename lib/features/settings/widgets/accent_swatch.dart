import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/accent_colors.dart';
import 'package:lakra_launcher/theme/components/settings_style.dart';

/// Muestra redonda de un color de acento.
class AccentSwatch extends StatelessWidget {
  const AccentSwatch({
    super.key,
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
              color: selected
                  ? SettingsStyle.swatchSelected
                  : SettingsStyle.swatchUnselected,
              width: 2,
            ),
          ),
          child: selected
              ? const Icon(
                  Icons.check_rounded,
                  size: 17,
                  color: SettingsStyle.swatchCheck,
                )
              : null,
        ),
      ),
    );
  }
}
