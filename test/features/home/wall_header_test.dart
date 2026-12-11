import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/features/home/widgets/header/wall_header.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';

Widget _header({int tab = 0}) => ProviderScope(
  child: MaterialApp(
    home: Scaffold(
      body: Column(
        children: [
          WallHeader(
            accent: Colors.green,
            tab: tab,
            onTab: (_) {},
            searchController: TextEditingController(),
            searchFocus: FocusNode(),
            hasQuery: false,
            onSearchChanged: (_) {},
            onSearchSubmitted: (_) {},
            onKeyboard: () {},
            onClearSearch: () {},
            onRefresh: () {},
            onAdd: () {},
            onBigPicture: () {},
            onSettings: () {},
            onDownloads: () {},
            genreLabel: 'Géneros · 3',
            onGenre: () {},
            viewMode: GameViewMode.grid,
            onViewMode: (_) {},
            summary: '3 JUEGOS',
          ),
          const Expanded(child: SizedBox.expand()),
        ],
      ),
    ),
  ),
);

void main() {
  for (final width in [800.0, 900.0, 1100.0, 1440.0]) {
    testWidgets('the header keeps a sane height at $width px', (tester) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_header());
      await tester.pump();

      expect(tester.takeException(), isNull);
      final height = tester.getSize(find.byType(WallHeader)).height;
      expect(height, lessThan(220));
    });
  }

  testWidgets('the selected tab is the only filled one', (tester) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_header(tab: 1));
    await tester.pump();

    expect(find.text('FAVORITOS'), findsOneWidget);
    expect(find.text('BIBLIOTECA'), findsOneWidget);
  });
}
