@TestOn('windows')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/features/library/data/scanners/epic_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

import 'scanner_test_support.dart';

void main() {
  late FakeMachine machine;
  const manifests = r'ProgramData/Epic/EpicGamesLauncher/Data/Manifests';

  setUp(() async => machine = await FakeMachine.create());
  tearDown(() => machine.dispose());

  EpicScanner scanner([FakeRegistry? registry, Map<String, String>? extra]) =>
      EpicScanner(
        environment: {...machine.environment, ...?extra},
        registry: registry ?? FakeRegistry(),
        logSink: (_) {},
      );

  Map<String, Object?> manifest(String appName, {Map<String, Object?>? extra}) {
    return {
      'AppName': appName,
      'DisplayName': 'Juego $appName',
      'InstallLocation': machine.path('Games/$appName'),
      'LaunchExecutable': 'Bin/$appName.exe',
      'CatalogNamespace': 'ns$appName',
      'CatalogItemId': 'item$appName',
      'MainGameAppName': appName,
      'AppCategories': ['public', 'games', 'applications'],
      'bIsIncompleteInstall': false,
      ...?extra,
    };
  }

  test('lee un manifiesto válido con su id de lanzamiento completo', () async {
    await machine.file('Games/Fortnite/Bin/Fortnite.exe');
    await machine.json('$manifests/a.item', manifest('Fortnite'));

    final games = await scanner().scan();

    expect(games, hasLength(1));
    final game = games.single;
    expect(game.id, 'epic:Fortnite');
    expect(game.name, 'Juego Fortnite');
    expect(game.platform, GamePlatform.epic);
    expect(game.launchTarget, 'nsFortnite:itemFortnite:Fortnite');
    expect(game.installLocation, isNotNull);
  });

  test('sin namespace usa solo el AppName para lanzar', () async {
    await machine.file('Games/Solo/Bin/Solo.exe');
    final data = manifest('Solo')
      ..remove('CatalogNamespace')
      ..remove('CatalogItemId');
    await machine.json('$manifests/a.item', data);

    final games = await scanner().scan();

    expect(games.single.launchTarget, 'Solo');
  });

  test('descarta manifiestos inválidos y explica el motivo', () async {
    await machine.file('Games/Ok/Bin/Ok.exe');
    await machine.file('Games/Dlc/Bin/Dlc.exe');
    await machine.file('Games/Engine/Bin/Engine.exe');
    await machine.file('Games/Half/Bin/Half.exe');
    await machine.directory('Games/NoExe');
    await machine.file('$manifests/roto.item', '{ no es json');
    await machine.json('$manifests/lista.item', ['AppName']);
    await machine.json(
      '$manifests/sin-app.item',
      manifest('')..['AppName'] = '',
    );
    await machine.json('$manifests/borrado.item', manifest('Borrado'));
    await machine.json(
      '$manifests/dlc.item',
      manifest('Dlc', extra: {'MainGameAppName': 'Ok'}),
    );
    await machine.json(
      '$manifests/engine.item',
      manifest(
        'Engine',
        extra: {
          'AppCategories': ['engines'],
        },
      ),
    );
    await machine.json(
      '$manifests/half.item',
      manifest('Half', extra: {'bIsIncompleteInstall': true}),
    );
    await machine.json('$manifests/noexe.item', manifest('NoExe'));
    await machine.json(
      '$manifests/relativa.item',
      manifest('Rel', extra: {'InstallLocation': r'Games\Rel'}),
    );
    await machine.json('$manifests/ok.item', manifest('Ok'));

    final epic = scanner();
    final games = await epic.scan();

    expect(games.map((game) => game.id), ['epic:Ok']);
    final log = epic.lastLog!.entries.join('\n');
    expect(log, contains('JSON no válido'));
    expect(log, contains('no es un objeto JSON'));
    expect(log, contains('sin AppName'));
    expect(log, contains('la carpeta de instalación no existe'));
    expect(log, contains('contenido adicional'));
    expect(log, contains('no es un juego'));
    expect(log, contains('instalación incompleta'));
    expect(log, contains('no existe su LaunchExecutable'));
    expect(log, contains('sin InstallLocation válida'));
  });

  test('sin carpeta de manifiestos no falla', () async {
    final epic = scanner();

    expect(await epic.scan(), isEmpty);
    expect(
      epic.lastLog!.entries.join('\n'),
      contains('no existe o no se puede leer'),
    );
  });

  test('lee manifiestos de la ruta AppDataPath del registro', () async {
    await machine.file('Games/Alt/Bin/Alt.exe');
    await machine.json('EpicData/Manifests/alt.item', manifest('Alt'));
    final registry = FakeRegistry({
      r'HKLM\SOFTWARE\Epic Games\EpicGamesLauncher': {
        'AppDataPath': '${machine.path('EpicData')}\\',
      },
    });

    final games = await scanner(registry).scan();

    expect(games.single.id, 'epic:Alt');
  });

  test('sin manifiestos usa LauncherInstalled.dat', () async {
    await machine.directory('Games/Rocket League');
    await machine.json(
      'ProgramData/Epic/UnrealEngineLauncher/LauncherInstalled.dat',
      {
        'InstallationList': [
          {
            'InstallLocation': machine.path('Games/Rocket League'),
            'AppName': 'Sugar',
            'NamespaceId': 'ns',
            'ItemId': 'item',
          },
          {
            'InstallLocation': machine.path('Games/Desinstalado'),
            'AppName': 'Gone',
          },
        ],
      },
    );

    final games = await scanner().scan();

    expect(games.single.id, 'epic:Sugar');
    expect(games.single.name, 'Rocket League');
    expect(games.single.launchTarget, 'ns:item:Sugar');
  });

  test(
    'sin manifiestos busca .egstore en las bibliotecas configuradas',
    () async {
      await machine.json('Library/Hades/.egstore/abc.mancpn', {
        'AppName': 'Min',
        'CatalogNamespace': 'ns',
        'CatalogItemId': 'item',
      });
      await machine.file('Library/Hades/Hades.exe');
      // Sin .egstore: no es de Epic aunque tenga un ejecutable.
      await machine.file('Library/Otro/Otro.exe');
      // Dos .mancpn: no se sabe cuál es el juego principal.
      await machine.json('Library/Mixto/.egstore/a.mancpn', {'AppName': 'A'});
      await machine.json('Library/Mixto/.egstore/b.mancpn', {'AppName': 'B'});

      final epic = scanner(null, {'LAKRA_EPIC_DIRS': machine.path('Library')});
      final games = await epic.scan();

      expect(games.single.id, 'epic:Min');
      expect(games.single.name, 'Hades');
      expect(games.single.launchTarget, 'ns:item:Min');
      final log = epic.lastLog!.entries.join('\n');
      expect(log, contains('no tiene .egstore'));
      expect(log, contains('varios .mancpn'));
    },
  );

  test(
    'no repite un juego visto en el manifiesto y en la biblioteca',
    () async {
      await machine.file('Program Files/Epic Games/Ok/Bin/Ok.exe');
      await machine.json(
        '$manifests/ok.item',
        manifest(
          'Ok',
          extra: {
            'InstallLocation': machine.path('Program Files/Epic Games/Ok'),
          },
        ),
      );
      await machine.json('Program Files/Epic Games/Ok/.egstore/x.mancpn', {
        'AppName': 'Ok',
      });
      await machine.json(
        'ProgramData/Epic/UnrealEngineLauncher/LauncherInstalled.dat',
        {
          'InstallationList': [
            {
              'InstallLocation': machine.path('Program Files/Epic Games/Ok'),
              'AppName': 'Ok',
            },
          ],
        },
      );

      final games = await scanner().scan();

      expect(games, hasLength(1));
      expect(games.single.name, 'Juego Ok');
    },
  );

  test('el diagnóstico no muestra la carpeta del usuario', () async {
    final epic = scanner();
    await epic.scan();

    final profile = machine.environment['USERPROFILE']!.toLowerCase();
    for (final line in epic.lastLog!.entries) {
      expect(line.toLowerCase(), isNot(contains(profile)));
    }
  });
}
