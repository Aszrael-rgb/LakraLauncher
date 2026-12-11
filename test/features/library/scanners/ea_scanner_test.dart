@TestOn('windows')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/features/library/data/scanners/ea_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/install_resolution.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

import 'scanner_test_support.dart';

void main() {
  late FakeMachine machine;

  setUp(() async => machine = await FakeMachine.create());
  tearDown(() => machine.dispose());

  EaScanner scanner(FakeRegistry registry, [Map<String, String>? extra]) =>
      EaScanner(
        environment: {...machine.environment, ...?extra},
        registry: registry,
        logSink: (_) {},
      );

  String log(EaScanner ea) => ea.lastLog!.entries.join('\n');

  test('omite claves vacías y lo anota en el diagnóstico', () async {
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\EA Games': {},
        r'HKLM\SOFTWARE\EA Games\Need for Speed Heat': {'': ''},
        r'HKLM\SOFTWARE\WOW6432Node\Origin Games': {},
        r'HKLM\SOFTWARE\WOW6432Node\Origin Games\195133': {},
      }),
    );

    expect(await ea.scan(), isEmpty);
    expect(log(ea), contains('Need for Speed Heat: clave vacía'));
    expect(log(ea), contains('195133: clave vacía'));
  });

  test('omite entradas cuya carpeta no existe', () async {
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\EA Games': {},
        r'HKLM\SOFTWARE\EA Games\Fantasma': {
          'Install Dir': machine.path('No/Existe'),
        },
      }),
    );

    expect(await ea.scan(), isEmpty);
    expect(log(ea), contains('la carpeta de instalación no existe'));
  });

  test('juego clásico: elige el ejecutable e ignora los auxiliares', () async {
    const folder = 'Program Files (x86)/Electronic Arts/Need for Speed Carbono';
    for (final exe in [
      'NFSC.exe',
      'nfs_inst.exe',
      'nfs_uninst.exe',
      'eauninstall.exe',
      'setup.exe',
      'nfsc_launcher.exe',
    ]) {
      await machine.file('$folder/$exe');
    }
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts': {},
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\EA Core': {
          'ClientPath': machine.path('EA/EADM.exe'),
        },
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\Need for Speed Carbono': {
          'DisplayName': 'Need for Speed™ Carbono',
          'Install Dir': '${machine.path(folder)}\\',
        },
        // El lanzador anotado aquí es auxiliar y lleva a la misma carpeta.
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\EA Core\Installed Games':
            {},
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\EA Core\Installed Games\eagames':
            {},
        r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\EA Core\Installed Games\eagames\NFS\x':
            {'GameLauncherPath': machine.path('$folder/nfsc_launcher.exe')},
      }),
    );

    final games = await ea.scan();

    expect(games, hasLength(1));
    final game = games.single;
    expect(game.name, 'Need for Speed™ Carbono');
    expect(game.platform, GamePlatform.ea);
    expect(game.launchTarget.toLowerCase(), endsWith(r'\nfsc.exe'));
    expect(game.id, 'ea:${game.launchTarget.toLowerCase()}');
    expect(log(ea), contains('repetido'));
  });

  test('no elige un ejecutable auxiliar aunque esté anotado', () async {
    await machine.file('Games/Solo/Launcher.exe');
    await machine.file('Games/Solo/Uninstall.exe');
    await machine.file('Games/Solo/CrashReporter.exe');
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\EA Games': {},
        r'HKLM\SOFTWARE\EA Games\Solo': {
          'Install Dir': machine.path('Games/Solo'),
          'exe': 'Launcher.exe',
        },
      }),
    );

    expect(await ea.scan(), isEmpty);
    expect(log(ea), contains('el ejecutable anotado es auxiliar'));
    expect(log(ea), contains('solo hay ejecutables auxiliares'));
  });

  test('con varios ejecutables dudosos no inventa uno', () async {
    await machine.file('Games/Raro/alpha.exe');
    await machine.file('Games/Raro/beta.exe');
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\EA Games': {},
        r'HKLM\SOFTWARE\EA Games\Juego Raro': {
          'Install Dir': machine.path('Games/Raro'),
        },
      }),
    );

    expect(await ea.scan(), isEmpty);
    expect(log(ea), contains('ninguno coincide con el nombre'));
  });

  test('resuelve una clave sin datos con el manifiesto de Origin', () async {
    await machine.file('Juegos/NFS Heat/NeedForSpeedHeat.exe');
    await machine.file('Juegos/NFS Heat/Cleanup.exe');
    final encoded = Uri.encodeQueryComponent(
      '${machine.path('Juegos/NFS Heat')}\\',
    );
    await machine.file(
      'ProgramData/Origin/LocalContent/Need For Speed Heat/Origin.OFR.50.0001.mfst',
      '?currentstate=kReadyToStart&id=Origin.OFR.50.0001'
          '&dipinstallpath=$encoded&previousstate=kInstalling',
    );
    final ea = scanner(
      FakeRegistry({
        r'HKLM\SOFTWARE\EA Games': {},
        r'HKLM\SOFTWARE\EA Games\Need for Speed Heat': {'': ''},
      }),
    );

    final games = await ea.scan();

    expect(games.single.name, 'Need For Speed Heat');
    expect(games.single.launchTarget, endsWith('NeedForSpeedHeat.exe'));
  });

  test(
    'en la biblioteca usa installerdata.xml para nombre y ejecutable',
    () async {
      await machine.file(
        'Program Files/EA Games/BF/__Installer/installerdata.xml',
        '''
<DiPManifest>
  <gameTitles>
    <gameTitle locale="es_ES">Battlefield ES</gameTitle>
    <gameTitle locale="en_US">Battlefield&#8482; Demo &amp; More</gameTitle>
  </gameTitles>
  <runtime>
    <launcher uid="trial">
      <filePath>[HKEY_LOCAL_MACHINE\\SOFTWARE\\EA Games\\BF\\Install Dir]bf_trial.exe</filePath>
      <trial>true</trial>
    </launcher>
    <launcher uid="main">
      <filePath>[HKEY_LOCAL_MACHINE\\SOFTWARE\\EA Games\\BF\\Install Dir]bf.exe</filePath>
      <trial>false</trial>
    </launcher>
  </runtime>
</DiPManifest>''',
      );
      await machine.file('Program Files/EA Games/BF/bf.exe');
      await machine.file('Program Files/EA Games/BF/bf_trial.exe');
      // Carpeta sin installerdata.xml: no se toma como juego.
      await machine.file('Program Files/EA Games/Suelto/Suelto.exe');

      final ea = scanner(FakeRegistry());
      final games = await ea.scan();

      expect(games.single.launchTarget, endsWith(r'\bf.exe'));
      expect(games.single.name, 'Battlefield™ Demo & More');
      expect(log(ea), contains('sin __Installer'));
    },
  );

  test(
    'deduplica el mismo juego visto en registro, desinstalación y biblioteca',
    () async {
      const folder = 'Program Files/EA Games/Need for Speed Heat';
      await machine.file('$folder/NeedForSpeedHeat.exe');
      await machine.file(
        '$folder/__Installer/installerdata.xml',
        '<runtime><launcher><filePath>NeedForSpeedHeat.exe</filePath>'
            '</launcher></runtime>',
      );
      final ea = scanner(
        FakeRegistry({
          r'HKLM\SOFTWARE\EA Games': {},
          r'HKLM\SOFTWARE\EA Games\Need for Speed Heat': {
            'Install Dir': '${machine.path(folder)}\\',
          },
          r'HKLM\SOFTWARE\WOW6432Node\EA Games': {},
          r'HKLM\SOFTWARE\WOW6432Node\EA Games\Need for Speed Heat': {
            'Install Dir': machine.path(folder),
          },
          r'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall': {},
          r'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{G}': {
            'DisplayName': 'Need for Speed™ Heat',
            'Publisher': 'Electronic Arts',
            'InstallLocation': machine.path(folder),
          },
          r'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{App}': {
            'DisplayName': 'EA app',
            'Publisher': 'Electronic Arts',
            'InstallLocation': machine.path('EA app'),
          },
        }),
      );

      final games = await ea.scan();

      expect(games, hasLength(1));
      expect(games.single.name, 'Need for Speed Heat');
    },
  );

  group('utilidades', () {
    test('reconoce ejecutables auxiliares sin descartar juegos', () {
      for (final helper in [
        'Uninstall.exe',
        'unins000.exe',
        'nfs_inst.exe',
        'eauninstall.exe',
        'EAappInstaller.exe',
        'setup.exe',
        'GameLauncher.exe',
        'CrashReporter.exe',
        'EasyAntiCheat_Setup.exe',
        'vcredist_x64.exe',
        'Cleanup.exe',
        'Touchup.exe',
        'OriginWebHelperService.exe',
      ]) {
        expect(isHelperExecutable(helper), isTrue, reason: helper);
      }
      for (final game in [
        'NFSC.exe',
        'Crash Bandicoot.exe',
        'ACOrigins.exe',
        'Dispatch.exe',
        'bf2042.exe',
        'Instinct.exe',
      ]) {
        expect(isHelperExecutable(game), isFalse, reason: game);
      }
    });

    test('puntúa por nombre e iniciales', () {
      expect(executableScore('NFSC.exe', 'Need for Speed™ Carbono'), 3);
      expect(executableScore('NeedForSpeedHeat.exe', 'Need for Speed Heat'), 3);
      expect(executableScore('other.exe', 'Need for Speed Heat'), 1);
      expect(executableScore('Launcher.exe', 'Launcher'), -1);
    });

    test('lee la ruta de un manifiesto .mfst', () {
      expect(
        parseOriginManifestInstallPath(
          '?id=x&dipinstallpath=C%3a%5cGames%5cNFS%5c&x=1',
        ),
        r'C:\Games\NFS\',
      );
      expect(parseOriginManifestInstallPath('?id=x'), isNull);
      expect(parseOriginManifestInstallPath(''), isNull);
    });
  });
}
