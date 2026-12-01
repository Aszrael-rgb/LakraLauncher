import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Lee los `appmanifest_*.acf` de todas las bibliotecas de Steam.
class SteamScanner implements PlatformScanner {
  @override
  Future<List<Game>> scan() async {
    final roots = <String>{
      if (Platform.environment['ProgramFiles(x86)'] case final root?)
        '$root\\Steam',
      if (Platform.environment['ProgramFiles'] case final root?) '$root\\Steam',
      if (Platform.environment['LOCALAPPDATA'] case final root?) '$root\\Steam',
    };
    final steamApps = <String>{};

    for (final root in roots) {
      final appsDirectory = Directory('$root\\steamapps');
      steamApps.add(appsDirectory.path);
      final librariesFile = File('${appsDirectory.path}\\libraryfolders.vdf');
      try {
        final contents = await librariesFile.readAsString();
        final pathPattern = RegExp(r'"path"\s+"((?:\\.|[^"])*)"');
        for (final match in pathPattern.allMatches(contents)) {
          final libraryPath = match.group(1)?.replaceAll('\\\\', '\\');
          if (libraryPath != null && libraryPath.isNotEmpty) {
            steamApps.add('$libraryPath\\steamapps');
          }
        }
      } on FileSystemException {
        continue;
      }
    }

    final games = <Game>[];
    for (final directoryPath in steamApps) {
      try {
        await for (final entry in Directory(
          directoryPath,
        ).list(followLinks: false)) {
          if (entry is! File || !entry.path.toLowerCase().endsWith('.acf')) {
            continue;
          }
          try {
            final contents = await entry.readAsString();
            final appId = _vdfValue(contents, 'appid');
            final name = _vdfValue(contents, 'name');
            if (appId == null ||
                name == null ||
                appId.isEmpty ||
                name.isEmpty) {
              continue;
            }
            games.add(
              Game(
                id: 'steam:$appId',
                name: name,
                platform: GamePlatform.steam,
                launchTarget: appId,
              ),
            );
          } on FileSystemException {
            continue;
          }
        }
      } on FileSystemException {
        continue;
      }
    }
    return games;
  }

  String? _vdfValue(String contents, String key) {
    final pattern = RegExp('"${RegExp.escape(key)}"\\s+"((?:\\\\.|[^"])*)"');
    final value = pattern.firstMatch(contents)?.group(1);
    return value?.replaceAll('\\\\"', '"').replaceAll('\\\\\\\\', '\\\\');
  }
}
