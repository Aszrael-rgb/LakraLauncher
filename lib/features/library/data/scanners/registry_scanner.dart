import 'dart:convert';
import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/platform_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

/// Plataformas que anotan sus juegos en el registro de Windows (EA, GOG,
/// Battle.net, Rockstar).
class RegistryScanner implements PlatformScanner {
  const RegistryScanner(this.platform, this.registryRoots);

  final GamePlatform platform;
  final List<String> registryRoots;

  @override
  Future<List<Game>> scan() async {
    final games = <Game>[];
    final knownExecutables = <String>{};
    for (final root in registryRoots) {
      late final ProcessResult result;
      try {
        result = await Process.run('reg.exe', [
          'query',
          root,
          '/s',
        ], runInShell: false);
      } on ProcessException {
        continue;
      }
      if (result.exitCode != 0) continue;
      final entries = _parseRegistryOutput(result.stdout.toString());
      for (final entry in entries) {
        final values = entry.values;
        final name =
            _registryValue(values, const [
              'GameName',
              'DisplayName',
              'ProductName',
              'InstallName',
            ]) ??
            entry.key.split(r'\').last;
        if (_isRegistryContainer(name)) continue;
        final installPath = _expandEnvironmentVariables(
          _registryValue(values, const [
            'path',
            'Install Dir',
            'InstallDir',
            'InstallPath',
            'InstallLocation',
            'InstallFolder',
          ]),
        );
        final executableValue = _registryValue(values, const [
          'exe',
          'GameExe',
          'Executable',
          'LaunchExecutable',
          'Client',
        ]);
        final executable = await _resolveGameExecutable(
          installPath,
          executableValue,
          name,
          entry.key,
        );
        if (executable == null ||
            !knownExecutables.add(executable.toLowerCase())) {
          continue;
        }
        games.add(
          Game(
            id: '${platform.name}:${executable.toLowerCase()}',
            name: name,
            platform: platform,
            launchTarget: executable,
          ),
        );
      }
    }
    return games;
  }

  List<({String key, Map<String, String> values})> _parseRegistryOutput(
    String output,
  ) {
    final entries = <({String key, Map<String, String> values})>[];
    String? currentKey;
    Map<String, String>? currentValues;
    for (final line in const LineSplitter().convert(output)) {
      final trimmed = line.trim();
      if (trimmed.startsWith('HKEY_')) {
        if (currentKey != null && currentValues != null) {
          entries.add((key: currentKey, values: currentValues));
        }
        currentKey = trimmed;
        currentValues = {};
        continue;
      }
      final match = RegExp(r'^(\S+)\s+REG_\w+\s+(.+)$').firstMatch(trimmed);
      if (match != null && currentValues != null) {
        currentValues[match.group(1)!.toLowerCase()] = match.group(2)!.trim();
      }
    }
    if (currentKey != null && currentValues != null) {
      entries.add((key: currentKey, values: currentValues));
    }
    return entries;
  }

  String? _registryValue(Map<String, String> values, List<String> names) {
    for (final name in names) {
      final value = values[name.toLowerCase()]?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  bool _isRegistryContainer(String name) =>
      name.toLowerCase().contains('launcher') ||
      name.toLowerCase().contains('uninstall') ||
      name.toLowerCase() == 'games' ||
      name.toLowerCase() == 'ea games';

  Future<String?> _resolveGameExecutable(
    String? installPath,
    String? executableValue,
    String name,
    String registryKey,
  ) async {
    final candidates = <String>[];
    if (executableValue != null) {
      final normalized = executableValue.replaceAll('"', '').trim();
      if (normalized.toLowerCase().endsWith('.exe')) {
        final isAbsolute =
            RegExp(r'^[a-zA-Z]:\\').hasMatch(normalized) ||
            normalized.startsWith(r'\\');
        candidates.add(
          isAbsolute || installPath == null
              ? normalized
              : '$installPath\\$normalized',
        );
      }
    }
    if (installPath != null && installPath.toLowerCase().endsWith('.exe')) {
      candidates.add(installPath);
    }
    for (final candidate in candidates) {
      if (_executableScore(candidate, name, registryKey) < 1) continue;
      if (await File(candidate).exists()) return File(candidate).absolute.path;
    }

    final directories = <String>[];
    if (installPath != null && !installPath.toLowerCase().endsWith('.exe')) {
      directories.add(installPath.replaceAll('"', '').trim());
    }
    for (final directory in directories) {
      try {
        final executables = await Directory(directory)
            .list(followLinks: false)
            .where(
              (entry) =>
                  entry is File && entry.path.toLowerCase().endsWith('.exe'),
            )
            .map((entry) => entry.path)
            .toList();
        if (executables.isEmpty) continue;
        executables.sort((left, right) {
          final leftScore = _executableScore(left, name, registryKey);
          final rightScore = _executableScore(right, name, registryKey);
          return rightScore.compareTo(leftScore);
        });
        if (_executableScore(executables.first, name, registryKey) > 1) {
          return executables.first;
        }
      } on FileSystemException {
        continue;
      }
    }
    return null;
  }

  String? _expandEnvironmentVariables(String? value) {
    if (value == null) return null;
    return value.replaceAllMapped(RegExp(r'%([^%]+)%'), (match) {
      final variable = match.group(1)!.toLowerCase();
      for (final entry in Platform.environment.entries) {
        if (entry.key.toLowerCase() == variable) return entry.value;
      }
      return match.group(0)!;
    });
  }

  int _executableScore(String path, String name, String registryKey) {
    final file = path.split(RegExp(r'[/\\]')).last.toLowerCase();
    if (RegExp(
      r'^(unins|uninstall|setup|installer|crash|report|update|launcher|'
      r'battlenet|eaapp|rockstarservice)',
    ).hasMatch(file)) {
      return -1;
    }
    final normalizedName = name.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final normalizedFile = file.replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (normalizedName.isNotEmpty && normalizedFile.contains(normalizedName)) {
      return 3;
    }
    final productKey = registryKey.split(r'\').last.toLowerCase();
    if (productKey.length >= 2 &&
        normalizedFile.contains(
          productKey.replaceAll(RegExp(r'[^a-z0-9]'), ''),
        )) {
      return 2;
    }
    return 1;
  }
}
