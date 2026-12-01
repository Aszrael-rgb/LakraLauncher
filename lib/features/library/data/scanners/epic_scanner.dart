import 'dart:convert';
import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Lee los manifiestos `.item` de Epic Games Launcher.
class EpicScanner implements PlatformScanner {
  @override
  Future<List<Game>> scan() async {
    final programData = Platform.environment['PROGRAMDATA'];
    if (programData == null || programData.isEmpty) return const [];
    final manifests = Directory(
      '$programData\\Epic\\EpicGamesLauncher\\Data\\Manifests',
    );
    final games = <Game>[];

    try {
      await for (final entry in manifests.list(followLinks: false)) {
        if (entry is! File || !entry.path.toLowerCase().endsWith('.item')) {
          continue;
        }
        try {
          final decoded = jsonDecode(await entry.readAsString());
          if (decoded is! Map<String, dynamic>) continue;
          final appName = decoded['AppName'] as String?;
          final displayName = decoded['DisplayName'] as String?;
          if (appName == null || appName.isEmpty) continue;
          games.add(
            Game(
              id: 'epic:$appName',
              name: displayName?.isNotEmpty == true ? displayName! : appName,
              platform: GamePlatform.epic,
              launchTarget: appName,
            ),
          );
        } on FileSystemException {
          continue;
        } on FormatException {
          continue;
        }
      }
    } on FileSystemException {
      return const [];
    }
    return games;
  }
}
