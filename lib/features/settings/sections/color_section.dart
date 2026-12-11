import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/widgets/section_label.dart';
import 'package:lakra_launcher/theme/components/settings_style.dart';
import 'package:lakra_launcher/theme/palette.dart';

/// Color y mascota del launcher: cada color trae su mascota, que asoma por la
/// esquina de la ventana.
class ColorSection extends ConsumerWidget {
  const ColorSection({super.key, required this.settings});

  final LauncherSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = settings.mascot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('COLOR Y MASCOTA'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final option in LauncherColor.values)
              _MascotChoice(
                key: ValueKey('color-${option.name}'),
                option: option,
                selected: current == option,
                onTap: () => ref
                    .read(launcherSettingsProvider.notifier)
                    .setThemeColor(option.color),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${current.label}: color de botones, bordes y selección.',
          style: TextStyle(fontSize: 12, color: SettingsStyle.secondaryText),
        ),
      ],
    );
  }
}

class _MascotChoice extends StatelessWidget {
  const _MascotChoice({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LauncherColor option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: option.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: option.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 74,
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
            decoration: BoxDecoration(
              color: option.color.withValues(alpha: selected ? 0.18 : 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: option.color.withValues(alpha: selected ? 1 : 0.35),
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  option.mascotAsset,
                  height: 44,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => const SizedBox(height: 44),
                ),
                const SizedBox(height: 4),
                Text(
                  option.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? LakraColors.fg
                        : SettingsStyle.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
