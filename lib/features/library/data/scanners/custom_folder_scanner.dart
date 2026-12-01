import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/data/supported_files.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Juegos sueltos en la carpeta `LakraLauncher\Custom` del usuario (o en la que
/// indique la variable de entorno `LAKRA_CUSTOM_DIR`).
class CustomFolderScanner implements PlatformScanner {
  @override
  Future<List<Game>> scan() async {
    final homeDirectory = Platform.environment['USERPROFILE'];
    final customPath =
        Platform.environment['LAKRA_CUSTOM_DIR'] ??
        (homeDirectory == null
            ? r'C:\LakraLauncher\Custom'
            : '$homeDirectory\\LakraLauncher\\Custom');
    final games = <Game>[];

    try {
      await for (final entry in Directory(
        customPath,
      ).list(followLinks: false)) {
        if (entry is! File) continue;
        final extension = entry.path.split('.').last.toLowerCase();
        if (!launchableExtensions.contains(extension)) continue;
        final name = entry.uri.pathSegments.last.replaceAll(
          RegExp(r'\.[^.]+$'),
          '',
        );
        games.add(
          Game(
            id: 'custom:${entry.path.toLowerCase()}',
            name: name,
            platform: GamePlatform.custom,
            launchTarget: entry.path,
          ),
        );
      }
    } on FileSystemException {
      return const [];
    }
    return games;
  }
}
