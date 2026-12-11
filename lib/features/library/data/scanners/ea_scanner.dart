import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/install_resolution.dart';
import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/data/scanners/scan_log.dart';
import 'package:lakra_launcher/features/library/data/scanners/windows_registry.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Juegos de EA app (antes Origin) y de los instaladores clásicos de EA.
///
/// Reúne candidatos de varias fuentes y solo crea un juego cuando puede
/// resolver un ejecutable real que no sea auxiliar:
/// 1. Registro: `EA Games`, `Origin Games` y las claves clásicas de
///    `Electronic Arts` (HKLM en sus dos vistas, y HKCU).
/// 2. `Electronic Arts\EA Core\Installed Games` (instalador EA Download
///    Manager).
/// 3. Entradas de desinstalación de Windows publicadas por Electronic Arts.
/// 4. Manifiestos `.mfst` de `%PROGRAMDATA%\Origin\LocalContent`.
/// 5. Carpetas de biblioteca (la predeterminada, la configurada en EA app u
///    Origin y las de `LAKRA_EA_DIRS`): solo sus subcarpetas directas que
///    tengan `__Installer\installerdata.xml`.
///
/// Si una entrada no trae ruta o el ejecutable no se puede elegir con
/// fiabilidad, se omite y queda anotado en el diagnóstico.
class EaScanner implements PlatformScanner {
  EaScanner({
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

  static const _gameRoots = [
    r'HKLM\SOFTWARE\EA Games',
    r'HKLM\SOFTWARE\WOW6432Node\EA Games',
    r'HKLM\SOFTWARE\Origin Games',
    r'HKLM\SOFTWARE\WOW6432Node\Origin Games',
    r'HKCU\SOFTWARE\EA Games',
    r'HKCU\SOFTWARE\Origin Games',
    r'HKLM\SOFTWARE\Electronic Arts',
    r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts',
  ];

  /// Subclaves de `Electronic Arts` que son del cliente, no juegos.
  static const _clientKeys = {
    'ea core',
    'ea desktop',
    'eadm',
    'electronic arts',
    'origin',
    'ea games',
    'ea app',
  };

  static const _uninstallRoots = [
    r'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
    r'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
    r'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
  ];

  static const _installDirValues = [
    'Install Dir',
    'InstallDir',
    'Install Location',
    'InstallLocation',
    'InstallPath',
    'InstallFolder',
    'path',
  ];

  static const _executableValues = [
    'exe',
    'GameExe',
    'Executable',
    'LaunchExecutable',
  ];

  @override
  Future<List<Game>> scan() async {
    final log = ScanLog('ea', environment: _environment, sink: logSink);
    lastLog = log;
    final candidates = <_EaCandidate>[
      ...await _registryCandidates(log),
      ...await _eaCoreCandidates(log),
      ...await _uninstallCandidates(log),
      ...await _localContentCandidates(log),
    ];
    for (final library in _libraryDirectories(await _configuredLibraries())) {
      candidates.addAll(await _libraryCandidates(library, log));
    }

    final games = <Game>[];
    final seenInstalls = <String>{};
    final seenExecutables = <String>{};
    for (final candidate in candidates) {
      final game = await _resolve(candidate, seenInstalls, log);
      if (game == null) continue;
      final executableKey = await canonicalKey(game.launchTarget);
      if (!seenExecutables.add(executableKey)) {
        log.skipped(candidate.label, 'repetido: mismo ejecutable que otro');
        continue;
      }
      if (game.installLocation case final install?) {
        seenInstalls.add(await canonicalKey(install));
      }
      games.add(game);
      log.found(game.name, candidate.origin);
    }
    log.checked('total', '${games.length} juegos de EA');
    return games;
  }

  // ---------------------------------------------------------------- fuentes

  Future<List<_EaCandidate>> _registryCandidates(ScanLog log) async {
    final candidates = <_EaCandidate>[];
    for (final root in _gameRoots) {
      final entries = await _registry.read(root, depth: 1);
      if (entries == null) {
        log.checked(root, 'no existe');
        continue;
      }
      final children = entries
          .where((entry) => _isDirectChild(root, entry.key))
          .where((entry) => !_clientKeys.contains(entry.name.toLowerCase()))
          .toList();
      log.checked(root, '${children.length} subclaves');
      for (final entry in children) {
        final label = 'clave $root\\${entry.name}';
        if (!entry.hasData) {
          log.skipped(label, 'clave vacía, sin ruta ni ejecutable');
          continue;
        }
        candidates.add(
          _EaCandidate(
            label: label,
            origin: 'registro',
            name: entry.value(const ['DisplayName', 'GameName', 'ProductName']),
            keyName: entry.name,
            installDir: entry.value(_installDirValues),
            executable: entry.value(_executableValues),
          ),
        );
      }
    }
    return candidates;
  }

  Future<List<_EaCandidate>> _eaCoreCandidates(ScanLog log) async {
    final candidates = <_EaCandidate>[];
    for (final root in const [
      r'HKLM\SOFTWARE\WOW6432Node\Electronic Arts\EA Core\Installed Games',
      r'HKLM\SOFTWARE\Electronic Arts\EA Core\Installed Games',
    ]) {
      final entries = await _registry.read(root, depth: 4);
      if (entries == null) continue;
      for (final entry in entries) {
        final launcher = cleanWindowsPath(
          entry.value(const ['GameLauncherPath']),
          _environment,
        );
        if (launcher == null) continue;
        candidates.add(
          _EaCandidate(
            label: 'EA Core ${entry.name}',
            origin: 'EA Core',
            keyName: entry.name,
            // El lanzador suele ser auxiliar: se usa su carpeta.
            installDir: File(launcher).parent.path,
            executable: launcher,
          ),
        );
      }
      log.checked(root, '${candidates.length} con GameLauncherPath');
    }
    return candidates;
  }

  Future<List<_EaCandidate>> _uninstallCandidates(ScanLog log) async {
    final candidates = <_EaCandidate>[];
    for (final root in _uninstallRoots) {
      final entries = await _registry.read(root, depth: 1);
      if (entries == null) continue;
      var count = 0;
      for (final entry in entries) {
        if (!_isDirectChild(root, entry.key)) continue;
        final publisher = entry.value(const ['Publisher']) ?? '';
        if (!publisher.toLowerCase().contains('electronic arts')) continue;
        final name = entry.value(const ['DisplayName']);
        final lowerName = name?.toLowerCase() ?? '';
        if (name == null ||
            lowerName == 'ea app' ||
            lowerName.startsWith('origin') ||
            lowerName.contains('ea desktop')) {
          continue;
        }
        count++;
        final icon = entry.value(const ['DisplayIcon'])?.split(',').first;
        candidates.add(
          _EaCandidate(
            label: 'desinstalación "$name"',
            origin: 'desinstalación de Windows',
            name: name,
            installDir: entry.value(const ['InstallLocation']),
            executable: icon != null && icon.toLowerCase().contains('.exe')
                ? icon
                : null,
          ),
        );
      }
      log.checked(root, '$count de Electronic Arts');
    }
    return candidates;
  }

  Future<List<_EaCandidate>> _localContentCandidates(ScanLog log) async {
    final programData =
        environmentValue(_environment, 'PROGRAMDATA') ?? r'C:\ProgramData';
    final root = joinWindowsPath(programData, r'Origin\LocalContent');
    final candidates = <_EaCandidate>[];
    final folders = <Directory>[];
    try {
      await for (final entry in Directory(root).list(followLinks: false)) {
        if (entry is Directory) folders.add(entry);
      }
    } on FileSystemException {
      log.checked(root, 'no existe');
      return candidates;
    }
    log.checked(root, '${folders.length} carpetas');

    for (final folder in folders) {
      final label = 'LocalContent ${baseName(folder.path)}';
      String? installPath;
      var manifests = 0;
      try {
        await for (final entry in folder.list(followLinks: false)) {
          if (entry is! File || !entry.path.toLowerCase().endsWith('.mfst')) {
            continue;
          }
          manifests++;
          installPath ??= parseOriginManifestInstallPath(
            await entry.readAsString(),
          );
        }
      } on FileSystemException catch (error) {
        log.error(label, error);
        continue;
      }
      if (manifests == 0) {
        log.skipped(label, 'sin manifiestos .mfst');
        continue;
      }
      if (installPath == null) {
        log.skipped(label, 'el manifiesto no indica dipinstallpath');
        continue;
      }
      candidates.add(
        _EaCandidate(
          label: label,
          origin: 'manifiesto de Origin',
          name: baseName(folder.path),
          installDir: installPath,
        ),
      );
    }
    return candidates;
  }

  Future<List<String>> _configuredLibraries() async {
    final libraries = <String>[];
    final localAppData = environmentValue(_environment, 'LOCALAPPDATA');
    if (localAppData != null) {
      final folder = Directory(
        joinWindowsPath(localAppData, r'Electronic Arts\EA Desktop'),
      );
      try {
        await for (final entry in folder.list(followLinks: false)) {
          final file = baseName(entry.path).toLowerCase();
          if (entry is! File ||
              !file.startsWith('user_') ||
              !file.endsWith('.ini')) {
            continue;
          }
          // Solo se lee la clave de la carpeta de descargas.
          final match = RegExp(
            r'^\s*user\.downloadinplacedir\s*=\s*(.+)$',
            multiLine: true,
            caseSensitive: false,
          ).firstMatch(await entry.readAsString());
          if (match != null) libraries.add(match.group(1)!);
        }
      } on FileSystemException {
        // Sin EA app instalada.
      }
    }
    final appData = environmentValue(_environment, 'APPDATA');
    if (appData != null) {
      try {
        final xml = await File(
          joinWindowsPath(appData, r'Origin\local.xml'),
        ).readAsString();
        final match = RegExp(
          r'key="DownloadInPlaceDir"[^>]*value="([^"]+)"',
        ).firstMatch(xml);
        if (match != null) libraries.add(_unescapeXml(match.group(1)!));
      } on FileSystemException {
        // Sin Origin.
      }
    }
    final configured = environmentValue(_environment, 'LAKRA_EA_DIRS');
    if (configured != null) libraries.addAll(configured.split(';'));
    return libraries;
  }

  List<String> _libraryDirectories(List<String> configured) {
    final directories = <String>[
      for (final name in const ['ProgramFiles', 'ProgramW6432'])
        if (environmentValue(_environment, name) case final root?) ...[
          joinWindowsPath(root, 'EA Games'),
          joinWindowsPath(root, 'Origin Games'),
        ],
      if (environmentValue(_environment, 'ProgramFiles(x86)') case final root?)
        joinWindowsPath(root, 'Origin Games'),
      for (final raw in configured) ?cleanWindowsPath(raw, _environment),
    ];
    final seen = <String>{};
    return [
      for (final directory in directories)
        if (seen.add(directory.toLowerCase())) directory,
    ];
  }

  Future<List<_EaCandidate>> _libraryCandidates(
    String library,
    ScanLog log,
  ) async {
    final candidates = <_EaCandidate>[];
    final folders = <Directory>[];
    try {
      await for (final entry in Directory(library).list(followLinks: false)) {
        if (entry is Directory) folders.add(entry);
      }
    } on FileSystemException {
      log.checked(library, 'biblioteca inexistente');
      return candidates;
    }
    log.checked(library, '${folders.length} carpetas en la biblioteca');
    for (final folder in folders) {
      final installerData = File(
        joinWindowsPath(folder.path, r'__Installer\installerdata.xml'),
      );
      if (!await installerData.exists()) {
        log.skipped(
          'carpeta ${baseName(folder.path)}',
          'sin __Installer\\installerdata.xml',
        );
        continue;
      }
      candidates.add(
        _EaCandidate(
          label: 'carpeta ${baseName(folder.path)}',
          origin: 'biblioteca de EA',
          installDir: folder.path,
        ),
      );
    }
    return candidates;
  }

  // ------------------------------------------------------------- resolución

  Future<Game?> _resolve(
    _EaCandidate candidate,
    Set<String> seenInstalls,
    ScanLog log,
  ) async {
    var installDir = cleanWindowsPath(candidate.installDir, _environment);
    String? explicitExecutable;
    if (installDir != null && installDir.toLowerCase().endsWith('.exe')) {
      explicitExecutable = installDir;
      installDir = File(installDir).parent.path;
    }
    if (candidate.executable case final raw?) {
      final cleaned = raw.replaceAll('"', '').trim();
      if (cleaned.toLowerCase().endsWith('.exe')) {
        explicitExecutable =
            cleanWindowsPath(cleaned, _environment) ??
            (installDir == null ? null : joinWindowsPath(installDir, cleaned));
      }
    }
    if (installDir == null && explicitExecutable == null) {
      log.skipped(candidate.label, 'no indica carpeta ni ejecutable');
      return null;
    }
    installDir ??= File(explicitExecutable!).parent.path;
    if (!await Directory(installDir).exists()) {
      log.skipped(candidate.label, 'la carpeta de instalación no existe');
      return null;
    }
    if (seenInstalls.contains(await canonicalKey(installDir))) {
      log.skipped(candidate.label, 'repetido: misma carpeta que otro');
      return null;
    }

    final installer = await readInstallerData(installDir);
    var name = candidate.name?.trim();
    if (name == null || name.isEmpty || RegExp(r'^\d+$').hasMatch(name)) {
      name = installer?.title ?? candidate.keyName;
    }
    if (name == null ||
        name.trim().isEmpty ||
        RegExp(r'^\d+$').hasMatch(name.trim())) {
      name = baseName(installDir);
    }
    name = name.trim();
    final hints = [?candidate.keyName, baseName(installDir)];

    String? executable;
    var reason = '';
    for (final relative in installer?.executables ?? const <String>[]) {
      final path =
          cleanWindowsPath(relative, _environment) ??
          joinWindowsPath(installDir, relative);
      if (isHelperExecutable(path)) continue;
      if (await File(path).exists()) {
        executable = path;
        reason = 'installerdata.xml';
        break;
      }
    }
    if (executable == null && explicitExecutable != null) {
      if (isHelperExecutable(explicitExecutable)) {
        reason = 'el ejecutable anotado es auxiliar';
      } else if (await File(explicitExecutable).exists()) {
        executable = explicitExecutable;
        reason = 'ejecutable anotado';
      } else {
        reason = 'el ejecutable anotado no existe';
      }
    }
    if (executable == null) {
      final choice = await chooseExecutable(installDir, name, hints);
      executable = choice.path;
      reason = executable == null
          ? (reason.isEmpty ? choice.reason : '$reason; ${choice.reason}')
          : choice.reason;
    }
    if (executable == null) {
      log.skipped(candidate.label, 'sin ejecutable fiable: $reason');
      return null;
    }

    final launchTarget = await longPath(executable);
    return Game(
      id: 'ea:${launchTarget.toLowerCase()}',
      name: name,
      platform: GamePlatform.ea,
      launchTarget: launchTarget,
      installLocation: await longPath(installDir),
    );
  }

  static bool _isDirectChild(String root, String key) {
    if (!key.toLowerCase().startsWith('${root.toLowerCase()}\\')) return false;
    return !key.substring(root.length + 1).contains(r'\');
  }
}

class _EaCandidate {
  const _EaCandidate({
    required this.label,
    required this.origin,
    this.name,
    this.keyName,
    this.installDir,
    this.executable,
  });

  final String label;
  final String origin;
  final String? name;
  final String? keyName;
  final String? installDir;
  final String? executable;
}

/// Lo útil de `__Installer\installerdata.xml`: el título y los ejecutables
/// que declara el juego (sin los de prueba).
class InstallerData {
  const InstallerData(this.title, this.executables);

  final String? title;
  final List<String> executables;
}

Future<InstallerData?> readInstallerData(String installDir) async {
  try {
    final xml = await File(
      joinWindowsPath(installDir, r'__Installer\installerdata.xml'),
    ).readAsString();
    return parseInstallerData(xml);
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
}

InstallerData parseInstallerData(String xml) {
  String? title;
  final titles = RegExp(
    r'<gameTitle([^>]*)>([^<]*)</gameTitle>',
  ).allMatches(xml).toList();
  for (final match in titles) {
    if (match.group(1)!.contains('en_US')) {
      title = match.group(2);
      break;
    }
  }
  title ??= titles.firstOrNull?.group(2);
  title = title == null ? null : _unescapeXml(title).trim();

  final executables = <String>[];
  final launchers = RegExp(
    r'<launcher\b[^>]*>(.*?)</launcher>',
    dotAll: true,
  ).allMatches(xml);
  for (final launcher in launchers) {
    final body = launcher.group(1)!;
    if (RegExp(r'<trial>\s*true\s*</trial>').hasMatch(body)) continue;
    final filePath = RegExp(r'<filePath>([^<]+)</filePath>').firstMatch(body);
    if (filePath == null) continue;
    // `[HKEY_LOCAL_MACHINE\SOFTWARE\...\Install Dir]Juego.exe` → `Juego.exe`.
    final path = _unescapeXml(
      filePath.group(1)!,
    ).replaceFirst(RegExp(r'^\[[^\]]*\]'), '').trim();
    if (path.toLowerCase().endsWith('.exe')) executables.add(path);
  }
  return InstallerData(
    title == null || title.isEmpty ? null : title,
    executables,
  );
}

/// Carpeta de instalación de un manifiesto `.mfst` de Origin, cuyo contenido
/// es una cadena de consulta (`?id=...&dipinstallpath=C%3a%5cJuegos%5c...`).
String? parseOriginManifestInstallPath(String contents) {
  final query = contents.trim().replaceFirst(RegExp(r'^\?'), '');
  for (final part in query.split('&')) {
    final separator = part.indexOf('=');
    if (separator < 0) continue;
    if (part.substring(0, separator).toLowerCase() != 'dipinstallpath') {
      continue;
    }
    try {
      final value = Uri.decodeQueryComponent(part.substring(separator + 1));
      return value.trim().isEmpty ? null : value.trim();
    } on ArgumentError {
      return null;
    }
  }
  return null;
}

String _unescapeXml(String text) => text
    .replaceAllMapped(RegExp(r'&#(x[0-9a-fA-F]+|\d+);'), (match) {
      final code = match.group(1)!;
      final value = code.startsWith('x')
          ? int.tryParse(code.substring(1), radix: 16)
          : int.tryParse(code);
      return value == null || value > 0x10FFFF
          ? match.group(0)!
          : String.fromCharCode(value);
    })
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');
