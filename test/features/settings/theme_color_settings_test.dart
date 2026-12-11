import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lakra_launcher/features/settings/data/launcher_settings_store.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/settings/sections/color_section.dart';
import 'package:lakra_launcher/theme/palette.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => LakraColors.tint = LakraColors.defaultTint);

  test('el color por defecto es Verde Nuclear, el del mono', () async {
    final settings = await LauncherSettingsStore().load();
    expect(settings.themeColor, LauncherColor.verdeNuclear.color);
    expect(settings.mascot, LauncherColor.verdeNuclear);
  });

  test('cada color se guarda y se recupera con su mascota', () async {
    final store = LauncherSettingsStore();
    for (final option in LauncherColor.values) {
      await store.save(
        LauncherSettings.defaults.copyWith(themeColor: option.color),
      );
      expect((await store.load()).mascot, option);
    }
  });

  test('un color que no es de ninguna mascota vuelve al mono', () async {
    SharedPreferences.setMockInitialValues({
      'settings_theme_color': const Color(0xFFE4E7EC).toARGB32(),
    });
    final loaded = await LauncherSettingsStore().load();
    expect(loaded.mascot, LauncherColor.verdeNuclear);
  });

  test('el modo día/noche antiguo se borra al guardar', () async {
    SharedPreferences.setMockInitialValues({'settings_theme_mode': 'day'});
    await LauncherSettingsStore().save(LauncherSettings.defaults);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('settings_theme_mode'), isFalse);
  });

  test('con cualquier mascota todo se sigue leyendo', () {
    for (final option in LauncherColor.values) {
      LakraColors.tint = option.color;
      final why = option.label;
      for (final panel in [
        LakraColors.bg,
        LakraColors.surface,
        LakraColors.surfaceLift,
      ]) {
        expect(
          LakraColors.contrast(LakraColors.fg, panel),
          greaterThanOrEqualTo(7),
          reason: why,
        );
        expect(
          LakraColors.contrast(LakraColors.fgDim, panel),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        expect(
          LakraColors.contrast(LakraColors.accentInk, panel),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
      }
      expect(
        LakraColors.contrast(LakraColors.line, LakraColors.surfaceLift),
        greaterThanOrEqualTo(3),
        reason: why,
      );
      expect(
        LakraColors.contrast(LakraColors.onAccent, LakraColors.accent),
        greaterThanOrEqualTo(4.5),
        reason: why,
      );
    }
  });

  test('las mascotas existen en los assets', () {
    for (final option in LauncherColor.values) {
      expect(
        File(option.mascotAsset).existsSync(),
        isTrue,
        reason: option.mascotAsset,
      );
    }
  });

  testWidgets('elegir un color en Configuración lo aplica', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(launcherSettingsProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ColorSection(
                settings: ref.watch(launcherSettingsProvider).requireValue,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('color-doritosBlue')));
    await tester.pumpAndSettle();
    expect(container.read(themeColorProvider), LauncherColor.doritosBlue.color);
    expect(LakraColors.tint, LauncherColor.doritosBlue.color);
    expect(find.textContaining('Doritos Blue: '), findsOneWidget);
  });
}
