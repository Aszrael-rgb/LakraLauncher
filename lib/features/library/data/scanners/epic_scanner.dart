import 'dart:convert';
import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/install_resolution.dart';
import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/scan_log.dart';
import 'package:lakra_launcher/features/library/data/scanners/windows_registry.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Juegos instalados con Epic Games Launcher.
///
/// Fuentes, de más a menos fiable:
/// 1. Manifiestos `.item` de `Data\Manifests` (en `%PROGRAMDATA%` o en la ruta
///    que Epic anota en el registro).
/// 2. `UnrealEngineLauncher\LauncherInstalled.dat`, la lista que Epic guarda de
///    sus instalaciones.
/// 3. Las carpetas de biblioteca (la predeterminada, la configurada en Epic y
///    las de `LAKRA_EPIC_DIRS`): en cada subcarpeta directa se busca
///    `.egstore\*.mancpn`, que identifica el juego. No se recorren discos.
///
/// El juego se abre con `com.epicgames.launcher://apps/<id>`; el id es
/// `namespace:item:AppName` cuando se conoce, o `AppName` sin más.
class EpicScanner implements PlatformScanner {
  EpicScanner({
    Map<String, String>? environment,
    RegistryReader registry = const Win32RegistryReader(),
    this.logSink,
  }) : _environment = environment ?? Platform.environment,
       _registry = registry;

  final Map<String, String> _environment;
  final RegistryReader _registry;
  final void Function(String message)? logSink;

  /// Diagnóstico del último [scan].
  ScanLog? lastLog;

  /// Carpetas que hay dentro de la biblioteca y no son juegos.
  static const _notGames = {
    'launcher',
    'directxredist',
    'epic online services',
  };

  @override
  Future<List<Game>> scan() async {
    final log = ScanLog('epic', environment: _environment, sink: logSink);
    lastLog = log;
    final found = _EpicFound(log);

    for (final directory in await _manifestDirectories(log)) {
      await _readManifests(directory, found, log);
    }
    await _readLauncherInstalled(found, log);
    for (final library in await _libraryDirectories(found, log)) {
      await _scanLibrary(library, found, log);
    }

    log.checked('total', '${found.games.length} juegos de Epic');
    return found.games;
  }

  String get _programData =>
      environmentValue(_environment, 'PROGRAMDATA') ?? r'C:\ProgramData';

  Future<List<String>> _manifestDirectories(ScanLog log) async {
    final directories = <String>[
      joinWindowsPath(_programData, r'Epic\EpicGamesLauncher\Data\Manifests'),
    ];
    for (final key in const [
      r'HKLM\SOFTWARE\Epic Games\EpicGamesLauncher',
      r'HKLM\SOFTWARE\WOW6432Node\Epic Games\EpicGamesLauncher',
    ]) {
      final entries = await _registry.read(key, depth: 0);
      final appData = cleanWindowsPath(
        entries?.firstOrNull?.value(const ['AppDataPath']),
        _environment,
      );
      log.checked(key, appData == null ? 'sin AppDataPath' : 'AppDataPath');
      if (appData != null) {
        directories.add(joinWindowsPath(appData, 'Manifests'));
      }
    }
    final eos = await _registry.read(r'HKCU\SOFTWARE\Epic Games\EOS', depth: 0);
    final metadata = cleanWindowsPath(
      eos?.firstOrNull?.value(const ['ModSdkMetadataDir']),
      _environment,
    );
    if (metadata != null) directories.add(metadata);
    return _unique(directories);
  }

  Future<void> _readManifests(
    String directory,
    _EpicFound found,
    ScanLog log,
  ) async {
    var count = 0;
    try {
      await for (final entry in Directory(directory).list(followLinks: false)) {
        if (entry is! File || !entry.path.toLowerCase().endsWith('.item')) {
          continue;
        }
        count++;
        await _readManifest(entry, found, log);
      }
    } on FileSystemException {
      log.checked(directory, 'no existe o no se puede leer');
      return;
    }
    log.checked(directory, '$count manifiestos .item');
  }

  Future<void> _readManifest(File file, _EpicFound found, ScanLog log) async {
    final label = 'manifiesto ${baseName(file.path)}';
    Map<String, dynamic> manifest;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        log.skipped(label, 'no es un objeto JSON');
        return;
      }
      manifest = decoded;
    } on FileSystemException catch (error) {
      log.error(label, error);
      return;
    } on FormatException {
      log.skipped(label, 'JSON no válido');
      return;
    }

    final appName = _string(manifest['AppName']);
    if (appName == null) {
      log.skipped(label, 'sin AppName');
      return;
    }
    if (manifest['bIsIncompleteInstall'] == true) {
      log.skipped(label, 'instalación incompleta');
      return;
    }
    final mainGame = _string(manifest['MainGameAppName']);
    if (mainGame != null && mainGame != appName) {
      log.skipped(label, 'es un contenido adicional de otro juego');
      return;
    }
    final categories = manifest['AppCategories'];
    if (categories is List &&
        categories.isNotEmpty &&
        !categories.any((category) => '$category'.toLowerCase() == 'games')) {
      log.skipped(label, 'no es un juego (${categories.join(', ')})');
      return;
    }
    final installLocation = cleanWindowsPath(
      _string(manifest['InstallLocation']),
      _environment,
    );
    if (installLocation == null) {
      log.skipped(label, 'sin InstallLocation válida');
      return;
    }
    if (!await Directory(installLocation).exists()) {
      log.skipped(label, 'la carpeta de instalación no existe');
      return;
    }
    final launchExecutable = _string(manifest['LaunchExecutable']);
    if (launchExecutable != null &&
        !await File(
          joinWindowsPath(installLocation, launchExecutable),
        ).exists()) {
      log.skipped(label, 'no existe su LaunchExecutable');
      return;
    }

    await found.add(
      appName: appName,
      name: _string(manifest['DisplayName']) ?? appName,
      namespace: _string(manifest['CatalogNamespace']),
      itemId: _string(manifest['CatalogItemId']),
      installLocation: installLocation,
      origin: label,
    );
  }

  Future<void> _readLauncherInstalled(_EpicFound found, ScanLog log) async {
    final file = File(
      joinWindowsPath(
        _programData,
        r'Epic\UnrealEngineLauncher\LauncherInstalled.dat',
      ),
    );
    List<dynamic> installations;
    try {
      final decoded = jsonDecode(await file.readAsString());
      final list = decoded is Map ? decoded['InstallationList'] : null;
      if (list is! List) {
        log.checked(file.path, 'sin InstallationList');
        return;
      }
      installations = list;
    } on FileSystemException {
      log.checked(file.path, 'no existe');
      return;
    } on FormatException {
      log.checked(file.path, 'JSON no válido');
      return;
    }
    log.checked(file.path, '${installations.length} instalaciones');

    for (final item in installations) {
      if (item is! Map) continue;
      final appName = _string(item['AppName']);
      final label = 'LauncherInstalled.dat ${appName ?? '(sin AppName)'}';
      if (appName == null) {
        log.skipped(label, 'sin AppName');
        continue;
      }
      if (found.hasApp(appName)) continue;
      final installLocation = cleanWindowsPath(
        _string(item['InstallLocation']),
        _environment,
      );
      if (installLocation == null ||
          !await Directory(installLocation).exists()) {
        log.skipped(label, 'la carpeta de instalación no existe');
        continue;
      }
      await found.add(
        appName: appName,
        name: baseName(installLocation),
        namespace: _string(item['NamespaceId']),
        itemId: _string(item['ItemId']),
        installLocation: installLocation,
        origin: 'LauncherInstalled.dat',
      );
    }
  }

  Future<List<String>> _libraryDirectories(
    _EpicFound found,
    ScanLog log,
  ) async {
    final directories = <String>[
      for (final name in const ['ProgramFiles', 'ProgramW6432'])
        if (environmentValue(_environment, name) case final root?)
          joinWindowsPath(root, 'Epic Games'),
      ...found.parentDirectories,
    ];
    final localAppData = environmentValue(_environment, 'LOCALAPPDATA');
    if (localAppData != null) {
      for (final folder in const ['Windows', 'WindowsEditor']) {
        final ini = File(
          joinWindowsPath(
            localAppData,
            'EpicGamesLauncher\\Saved\\Config\\$folder\\GameUserSettings.ini',
          ),
        );
        try {
          final match = RegExp(
            r'^\s*DefaultAppInstallLocation\s*=\s*(.+)$',
            multiLine: true,
          ).firstMatch(await ini.readAsString());
          final path = cleanWindowsPath(match?.group(1), _environment);
          if (path != null) directories.add(path);
        } on FileSystemException {
          continue;
        }
      }
    }
    final configured = environmentValue(_environment, 'LAKRA_EPIC_DIRS');
    if (configured != null) {
      for (final part in configured.split(';')) {
        final path = cleanWindowsPath(part, _environment);
        if (path != null) directories.add(path);
      }
    }
    return _unique(directories);
  }

  Future<void> _scanLibrary(
    String library,
    _EpicFound found,
    ScanLog log,
  ) async {
    final folders = <Directory>[];
    try {
      await for (final entry in Directory(library).list(followLinks: false)) {
        if (entry is Directory &&
            !_notGames.contains(baseName(entry.path).toLowerCase())) {
          folders.add(entry);
        }
      }
    } on FileSystemException {
      log.checked(library, 'biblioteca inexistente');
      return;
    }
    log.checked(library, '${folders.length} carpetas en la biblioteca');

    for (final folder in folders) {
      if (await found.hasInstall(folder.path)) continue;
      final label = 'carpeta ${baseName(folder.path)}';
      final tickets = <Map<String, dynamic>>[];
      try {
        await for (final entry in Directory(
          joinWindowsPath(folder.path, '.egstore'),
        ).list(followLinks: false)) {
          if (entry is! File || !entry.path.toLowerCase().endsWith('.mancpn')) {
            continue;
          }
          try {
            final decoded = jsonDecode(await entry.readAsString());
            if (decoded is Map<String, dynamic>) tickets.add(decoded);
          } on FormatException {
            log.skipped('${baseName(entry.path)} en $label', 'JSON no válido');
          }
        }
      } on FileSystemException {
        log.skipped(label, 'no tiene .egstore (no es una instalación de Epic)');
        continue;
      }
      final apps = {
        for (final ticket in tickets) ?_string(ticket['AppName']): ticket,
      };
      if (apps.isEmpty) {
        log.skipped(label, '.egstore sin un .mancpn válido');
        continue;
      }
      if (apps.length > 1) {
        log.skipped(label, 'varios .mancpn (juego y contenidos adicionales)');
        continue;
      }
      final ticket = apps.values.single;
      final appName = apps.keys.single;
      if (found.hasApp(appName)) continue;
      await found.add(
        appName: appName,
        name: baseName(folder.path),
        namespace: _string(ticket['CatalogNamespace']),
        itemId: _string(ticket['CatalogItemId']),
        installLocation: folder.path,
        origin: '.egstore de la biblioteca',
      );
    }
  }

  static String? _string(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _unique(List<String> paths) {
    final seen = <String>{};
    return [
      for (final path in paths)
        if (seen.add(path.toLowerCase().replaceAll(RegExp(r'\\+$'), ''))) path,
    ];
  }
}

/// Juegos encontrados hasta ahora, sin repetir AppName ni carpeta.
class _EpicFound {
  _EpicFound(this.log);

  final ScanLog log;
  final games = <Game>[];
  final _apps = <String>{};
  final _installs = <String>{};
  final parentDirectories = <String>[];

  bool hasApp(String appName) => _apps.contains(appName.toLowerCase());

  Future<bool> hasInstall(String path) async =>
      _installs.contains(await canonicalKey(path));

  Future<void> add({
    required String appName,
    required String name,
    required String? namespace,
    required String? itemId,
    required String installLocation,
    required String origin,
  }) async {
    if (hasApp(appName)) {
      log.skipped('"$name" ($origin)', 'repetido: ya se encontró su AppName');
      return;
    }
    final install = await canonicalKey(installLocation);
    if (!_installs.add(install)) {
      log.skipped('"$name" ($origin)', 'repetido: misma carpeta que otro');
      return;
    }
    _apps.add(appName.toLowerCase());
    final parent = File(installLocation).parent.path;
    parentDirectories.add(parent);
    games.add(
      Game(
        id: 'epic:$appName',
        name: name,
        platform: GamePlatform.epic,
        launchTarget: namespace != null && itemId != null
            ? '$namespace:$itemId:$appName'
            : appName,
        installLocation: await longPath(installLocation),
      ),
    );
    log.found(name, origin);
  }
}
