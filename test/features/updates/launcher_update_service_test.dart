import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/features/updates/launcher_update_service.dart';

const _base = 'https://github.com/Aszrael-rgb/LakraLauncher/releases/download';

http.Client _github(List<String> assets, {String tag = 'v99.0.0'}) =>
    MockClient((request) async {
      return http.Response(
        jsonEncode({
          'tag_name': tag,
          'name': 'Lakra Launcher',
          'body': 'Notas',
          'assets': [
            for (final name in assets)
              {'name': name, 'browser_download_url': '$_base/$tag/$name'},
          ],
        }),
        200,
      );
    });

const _portableAssets = [
  'LakraLauncher-Portable-x64.exe',
  'LakraLauncher-Portable-x64.sha256',
];
const _installerAssets = [
  'LakraLauncher-Setup-x64.exe',
  'LakraLauncher-Setup-x64.sha256',
];

void main() {
  group('checkForUpdate', () {
    test(
      'la portable ve una release que solo trae el paquete portable',
      () async {
        final service = LauncherUpdateService(
          client: _github(_portableAssets),
          portable: true,
        );
        final release = await service.checkForUpdate();
        expect(release?.version, '99.0.0');
        expect(release?.hasPortable, isTrue);
        expect(service.available.value, same(release));
      },
      skip: !Platform.isWindows,
    );

    test('la instalada ignora una release sin instalador', () async {
      final service = LauncherUpdateService(
        client: _github(_portableAssets),
        portable: false,
      );
      expect(await service.checkForUpdate(), isNull);
      expect(service.available.value, isNull);
    }, skip: !Platform.isWindows);

    test('la instalada ve una release con instalador', () async {
      final service = LauncherUpdateService(
        client: _github([..._installerAssets, ..._portableAssets]),
        portable: false,
      );
      expect((await service.checkForUpdate())?.hasInstaller, isTrue);
    }, skip: !Platform.isWindows);

    test('sin versión más nueva no hay aviso', () async {
      final service = LauncherUpdateService(
        client: _github(_portableAssets, tag: 'v0.0.1'),
        portable: true,
      );
      expect(await service.checkForUpdate(), isNull);
      expect(service.available.value, isNull);
    }, skip: !Platform.isWindows);
  });

  group('ruta del .exe portable', () {
    test('lee la ruta que pasa el .exe portable', () {
      expect(
        LaunchOptions.portableExeFrom([
          '--lakra-portable-runtime',
          r'--lakra-portable-exe=C:\Juegos\LKR\LakraLauncher-Portable-x64.exe',
        ]),
        r'C:\Juegos\LKR\LakraLauncher-Portable-x64.exe',
      );
      expect(LaunchOptions.portableExeFrom(['--minimized']), isNull);
      expect(LaunchOptions.portableExeFrom(['--lakra-portable-exe=']), isNull);
    });

    test('reemplaza el .exe que abrió el usuario', () {
      expect(
        LauncherUpdateService.portableTarget(
          launchedFrom: r'D:\Apps\LakraLauncher-Portable-x64.exe',
          environment: const {'USERPROFILE': r'C:\Users\yo'},
        ),
        r'D:\Apps\LakraLauncher-Portable-x64.exe',
      );
    });

    test('sin ruta conocida usa Descargas', () {
      expect(
        LauncherUpdateService.portableTarget(
          environment: const {'USERPROFILE': r'C:\Users\yo'},
        ),
        r'C:\Users\yo\Downloads\LakraLauncher-Portable-x64.exe',
      );
    });

    test('el script espera al launcher antes de reemplazar el .exe', () {
      const script = LauncherUpdateService.portableSwapScript;
      expect(
        script.indexOf('Wait-Process'),
        lessThan(script.indexOf('Copy-Item')),
      );
      expect(script, contains(r'Start-Process -FilePath $run'));
    });
  });
}
