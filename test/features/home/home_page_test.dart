// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:lakra_launcher/features/home/home_page.dart';
import 'package:lakra_launcher/features/home/widgets/header/wall_header.dart';
import 'package:lakra_launcher/features/library/data/steam_metadata_service.dart';
import 'package:lakra_launcher/features/library/models/game.dart';
import 'package:lakra_launcher/features/library/providers/library_providers.dart';
import 'package:lakra_launcher/features/library/widgets/featured_door/featured_door.dart';
import 'package:lakra_launcher/features/library/widgets/poster_card.dart';
import 'package:lakra_launcher/features/settings/models/launcher_settings.dart';
import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';
import 'package:lakra_launcher/shared/input/gamepad_input.dart';

class _TestLauncherSettingsNotifier extends LauncherSettingsNotifier {
  @override
  Future<LauncherSettings> build() async =>
      const LauncherSettings(reduceMotion: true);
}

Widget _homeApp(List<Game> games) => ProviderScope(
  overrides: [
    gamesProvider.overrideWith((ref) async => games),
    launcherSettingsProvider.overrideWith(_TestLauncherSettingsNotifier.new),
  ],
  child: const MaterialApp(home: LakraHomePage()),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('search filters games reactively with fuzzy matching', () async {
    final games = [
      const Game(
        id: 'steam:1',
        name: 'Stardew Valley',
        platform: GamePlatform.steam,
        launchTarget: '1',
      ),
      const Game(
        id: 'epic:2',
        name: 'Alan Wake 2',
        platform: GamePlatform.epic,
        launchTarget: 'alan-wake-2',
      ),
    ];
    final container = ProviderContainer(
      overrides: [
        gamesProvider.overrideWith((ref) async => games),
        launcherSettingsProvider.overrideWith(
          _TestLauncherSettingsNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);

    final library = await container.read(presentedGamesProvider.future);
    expect(
      library.map((game) => game.displayName),
      containsAll(['Stardew Valley', 'Alan Wake 2']),
    );

    container.read(searchQueryProvider.notifier).state = 'strdew';

    final filtered =
        container.read(filteredGamesProvider).valueOrNull ?? const [];
    expect(filtered.map((game) => game.displayName), [
      contains('Stardew Valley'),
    ]);
    expect(filtered.any((game) => game.displayName == 'Alan Wake 2'), isFalse);
  });

  testWidgets('category chips filter the visible library by tag', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamesProvider.overrideWith(
            (ref) async => const [
              Game(
                id: 'steam:1',
                name: 'First Game',
                platform: GamePlatform.steam,
                launchTarget: '1',
                tags: ['Action'],
              ),
              Game(
                id: 'steam:2',
                name: 'Second Game',
                platform: GamePlatform.steam,
                launchTarget: '2',
                tags: ['RPG'],
              ),
            ],
          ),
          selectedTagProvider.overrideWith((ref) => 'Action'),
          launcherSettingsProvider.overrideWith(
            _TestLauncherSettingsNotifier.new,
          ),
        ],
        child: const MaterialApp(home: LakraHomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First Game'), findsOneWidget);
    expect(find.text('Second Game'), findsNothing);
  });

  testWidgets('settings switch the library to list mode', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamesProvider.overrideWith(
            (ref) async => const [
              Game(
                id: 'steam:42',
                name: 'Sample Game',
                platform: GamePlatform.steam,
                launchTarget: '42',
              ),
            ],
          ),
          launcherSettingsProvider.overrideWith(
            _TestLauncherSettingsNotifier.new,
          ),
        ],
        child: const MaterialApp(home: LakraHomePage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Configuración'));
    await tester.pumpAndSettle();
    final listaFinder = find.text('Lista');
    await tester.ensureVisible(listaFinder);
    await tester.tap(listaFinder);
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('grid cards show the title and platform', (tester) async {
    await tester.pumpWidget(
      _homeApp([
        const Game(
          id: 'steam:9',
          name: 'Tag Showcase',
          platform: GamePlatform.steam,
          launchTarget: '9',
          tags: ['Action', 'RPG'],
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tag Showcase'), findsOneWidget);
    expect(find.text('STEAM'), findsOneWidget);
    expect(find.byType(PosterCard), findsOneWidget);
  });

  testWidgets('escape hides the popup', (tester) async {
    final calls = <String>[];
    const channel = MethodChannel('window_manager');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await tester.pumpWidget(_homeApp(const []));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(calls, contains('hide'));
  });

  testWidgets('add game asks whether it is an emulator game', (tester) async {
    await tester.pumpWidget(_homeApp(const []));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Añadir juego'));
    await tester.pumpAndSettle();

    expect(find.text('¿Qué tipo de juego quieres añadir?'), findsOneWidget);
    expect(find.text('Juego normal'), findsOneWidget);
    expect(find.text('Juego de emulador'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets('tabs open La tienda de la esquina and return to the library', (
    tester,
  ) async {
    await tester.pumpWidget(_homeApp(const []));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('La tienda de la esquina'));
    await tester.tap(find.text('La tienda de la esquina'));
    await tester.pumpAndSettle();

    // Pestaña + título del mural.
    expect(find.text('La tienda de la esquina'), findsWidgets);
    expect(
      find.text('Catálogo público · solo fichas y portadas'),
      findsOneWidget,
    );
    await tester.tap(find.text('Biblioteca'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Actualizar biblioteca'), findsOneWidget);
  });

  testWidgets('favorites tab only lists starred games', (tester) async {
    await tester.pumpWidget(
      _homeApp(const [
        Game(
          id: 'steam:1',
          name: 'Plain Game',
          platform: GamePlatform.steam,
          launchTarget: '1',
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plain Game'), findsOneWidget);

    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('Plain Game'), findsNothing);
    expect(find.text('Aún no tienes favoritos'), findsOneWidget);
  });

  testWidgets('Big Picture opens from the top bar and exits with back', (
    tester,
  ) async {
    await tester.pumpWidget(
      _homeApp(const [
        Game(
          id: 'steam:1',
          name: 'First Game',
          platform: GamePlatform.steam,
          launchTarget: '1',
        ),
        Game(
          id: 'steam:2',
          name: 'Second Game',
          platform: GamePlatform.steam,
          launchTarget: '2',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Modo Big Picture (Start + Back, 1 s)'));
    await tester.pumpAndSettle();
    expect(find.text('BIG PICTURE'), findsWidgets);
    expect(find.text('FIRST GAME'), findsWidgets);

    GamepadInput.dispatch('right');
    await tester.pumpAndSettle();
    expect(find.text('SECOND GAME'), findsWidgets);

    GamepadInput.dispatch('back');
    await tester.pumpAndSettle();
    expect(find.text('BIG PICTURE'), findsNothing);
    expect(find.byTooltip('Actualizar biblioteca'), findsOneWidget);
  });

  testWidgets('gamepad navigates the launcher and types with its keyboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      _homeApp([
        const Game(
          id: 'steam:1',
          name: 'First Game',
          platform: GamePlatform.steam,
          launchTarget: '1',
        ),
        const Game(
          id: 'steam:2',
          name: 'Second Game',
          platform: GamePlatform.steam,
          launchTarget: '2',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    GamepadInput.dispatch('right');
    GamepadInput.dispatch('accept');
    await tester.pumpAndSettle();
    expect(find.text('SECOND GAME'), findsWidgets);

    GamepadInput.dispatch('back');
    await tester.pumpAndSettle();
    GamepadInput.dispatch('keyboard');
    await tester.pumpAndSettle();
    expect(find.text('TECLADO'), findsOneWidget);

    GamepadInput.dispatch('accept');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      'Q',
    );

    GamepadInput.dispatch('back');
    await tester.pumpAndSettle();
    // LB/RB recorren las pestañas: Biblioteca → Favoritos → La tienda.
    GamepadInput.dispatch('rightShoulder');
    GamepadInput.dispatch('rightShoulder');
    await tester.pumpAndSettle();
    expect(
      find.text('Catálogo público · solo fichas y portadas'),
      findsOneWidget,
    );

    GamepadInput.dispatch('keyboard');
    await tester.pumpAndSettle();
    expect(find.text('TECLADO'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('emulator metadata search uses its Lakra-assigned name', (
    tester,
  ) async {
    String? searchedTerm;
    final steamService = SteamMetadataService(
      client: MockClient((request) async {
        if (request.url.path == '/api/storesearch/') {
          searchedTerm = request.url.queryParameters['term'];
          return http.Response(
            jsonEncode({
              'items': [
                {'id': 42, 'name': 'Steam Match'},
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            '42': {
              'success': true,
              'data': {'header_image': 'https://cdn.steamstatic.com/42.jpg'},
            },
          }),
          200,
        );
      }),
    );
    addTearDown(steamService.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamesProvider.overrideWith(
            (ref) async => const [
              Game(
                id: 'emulator:rom-path',
                name: 'rom-file-name',
                platform: GamePlatform.emulator,
                launchTarget: 'C:\\Games\\rom-file-name.rom',
                isManual: true,
                emulatorPath: 'C:\\Emulators\\emulator.exe',
              ),
            ],
          ),
          launcherSettingsProvider.overrideWith(
            _TestLauncherSettingsNotifier.new,
          ),
          steamMetadataServiceProvider.overrideWithValue(steamService),
        ],
        child: const MaterialApp(home: LakraHomePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(searchedTerm, isNull);

    await tester.tap(find.byTooltip('Editar nombre y portada'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'My Steam Game');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(searchedTerm, 'My Steam Game');
  });

  testWidgets('wide windows show the shutter panel for the focused game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _homeApp(const [
        Game(
          id: 'steam:1',
          name: 'First Game',
          platform: GamePlatform.steam,
          launchTarget: '1',
        ),
        Game(
          id: 'steam:2',
          name: 'Second Game',
          platform: GamePlatform.steam,
          launchTarget: '2',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('FIRST GAME'), findsWidgets);
    expect(find.text('FICHA'), findsOneWidget);

    // El contenido de la persiana queda centrado bajo la luz, no pegado a un lado.
    final door = tester.getCenter(find.byType(FeaturedDoor));
    final content = tester.getCenter(
      find.byKey(const Key('featured-door-content')),
    );
    expect((content.dx - door.dx).abs(), lessThan(14));

    GamepadInput.dispatch('right');
    await tester.pumpAndSettle();
    expect(find.text('SECOND GAME'), findsWidgets);
  });

  testWidgets('the header stays compact inside the library', (tester) async {
    await tester.pumpWidget(
      _homeApp(const [
        Game(
          id: 'steam:1',
          name: 'First Game',
          platform: GamePlatform.steam,
          launchTarget: '1',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(WallHeader)).height, lessThan(220));
  });

  testWidgets('library fits minimum and wide desktop sizes', (tester) async {
    for (final size in [const Size(900, 650), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        _homeApp([
          const Game(
            id: 'steam:1',
            name: 'Wide World RPG',
            platform: GamePlatform.steam,
            launchTarget: '1',
            tags: ['Adventure', 'Action RPG', 'Open World', 'Story Rich'],
          ),
          const Game(
            id: 'custom:2',
            name: 'Small Screen Strategy',
            platform: GamePlatform.custom,
            launchTarget: 'strategy.exe',
            tags: ['Strategy', 'Turn-Based'],
          ),
        ]),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
