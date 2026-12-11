import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/widgets/poster_card.dart';
import 'package:lakra_launcher/features/library/widgets/ticket_row.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/features/store/corner_store_screen.dart';
import 'package:lakra_launcher/features/store/data/catalog_source.dart';
import 'package:lakra_launcher/shared/animations/spray_corners.dart';

class _Settings extends LauncherSettingsNotifier {
  @override
  Future<LauncherSettings> build() async =>
      const LauncherSettings(reduceMotion: true);
}

class _FakeSource implements CatalogSource {
  @override
  String get name => 'Prueba';

  @override
  Future<List<CatalogItem>> fetch({String query = ''}) async => [
    CatalogItem(
      id: 'a',
      title: 'Juego A',
      url: Uri.parse('https://example.com/a'),
    ),
    CatalogItem(
      id: 'b',
      title: 'Juego B',
      url: Uri.parse('https://example.com/b'),
    ),
  ];

  @override
  void close() {}
}

const _game = Game(
  id: 'steam:1',
  name: 'Stardew Valley',
  platform: GamePlatform.steam,
  launchTarget: '1',
);

Widget _app(Widget child) => ProviderScope(
  overrides: [launcherSettingsProvider.overrideWith(_Settings.new)],
  child: MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

Future<void> _hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  addTearDown(mouse.removePointer);
  await tester.pump();
  await mouse.moveTo(tester.getCenter(target));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'un cartel de la biblioteca o de favoritos dibuja el borde al pasar el cursor',
    (tester) async {
      await tester.pumpWidget(
        _app(
          PosterCard(
            game: _game,
            accentColor: Colors.teal,
            selected: false,
            width: 180,
            onTap: () {},
            onEdit: () {},
            onToggleFavorite: () {},
          ),
        ),
      );
      expect(
        tester.widget<SprayCorners>(find.byType(SprayCorners)).active,
        isFalse,
      );

      await _hover(tester, find.byType(PosterCard));
      final corners = tester.widget<SprayCorners>(find.byType(SprayCorners));
      expect(corners.active, isTrue);
      expect(corners.color, Colors.teal);
    },
  );

  testWidgets(
    'la fila de la vista de lista dibuja el borde al pasar el cursor',
    (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 600,
            height: 66,
            child: TicketRow(
              game: _game,
              accentColor: Colors.teal,
              selected: false,
              onTap: () {},
              onEdit: () {},
              onToggleFavorite: () {},
            ),
          ),
        ),
      );
      Color? barColor() {
        final row = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(TicketRow),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .firstWhere((container) => container.decoration != null);
        return ((row.decoration! as BoxDecoration).border! as Border)
            .left
            .color;
      }

      expect(barColor(), isNot(Colors.teal));

      await _hover(tester, find.byType(TicketRow));
      expect(barColor(), Colors.teal);
    },
  );

  testWidgets(
    'los carteles de La tienda de la esquina dibujan el borde al pasar el cursor',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 1400,
            height: 900,
            child: CornerStoreScreen(
              steamSource: _FakeSource(),
              gogSource: _FakeSource(),
              steamRipSource: _FakeSource(),
              steamUnlockedSource: _FakeSource(),
              piviGamesSource: _FakeSource(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Juego A'), findsOneWidget);
      // El primer cartel viene seleccionado por el teclado: ya tiene su borde.
      int active() => tester
          .widgetList<SprayCorners>(find.byType(SprayCorners))
          .where((corners) => corners.active)
          .length;
      final before = active();

      await _hover(tester, find.text('Juego B'));
      expect(active(), greaterThan(before));
    },
  );
}
