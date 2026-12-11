import 'dart:convert';
import 'dart:io';

import 'package:lakra_launcher/features/library/data/scanners/windows_registry.dart';

/// Registro falso: cada clave es una ruta completa con sus valores.
class FakeRegistry implements RegistryReader {
  FakeRegistry([Map<String, Map<String, String>>? keys]) : keys = keys ?? {};

  final Map<String, Map<String, String>> keys;

  @override
  Future<List<RegistryEntry>?> read(String path, {int depth = 2}) async {
    final lower = path.toLowerCase();
    if (!keys.keys.any((key) => key.toLowerCase() == lower)) return null;
    final rootDepth = path.split(r'\').length;
    return [
      for (final entry in keys.entries)
        if (entry.key.toLowerCase() == lower ||
            (entry.key.toLowerCase().startsWith('$lower\\') &&
                entry.key.split(r'\').length - rootDepth <= depth))
          RegistryEntry(entry.key, {
            for (final value in entry.value.entries)
              value.key.toLowerCase(): value.value,
          }),
    ];
  }
}

/// Carpeta temporal con un árbol de Windows de mentira.
class FakeMachine {
  FakeMachine(this.root);

  final Directory root;

  static Future<FakeMachine> create() async =>
      FakeMachine(await Directory.systemTemp.createTemp('lkr-scan-'));

  String path(String relative) =>
      '${root.path}\\${relative.replaceAll('/', r'\')}';

  /// Variables de entorno que apuntan solo a la carpeta temporal.
  Map<String, String> get environment => {
    'PROGRAMDATA': path('ProgramData'),
    'LOCALAPPDATA': path('Users/me/AppData/Local'),
    'APPDATA': path('Users/me/AppData/Roaming'),
    'USERPROFILE': path('Users/me'),
    'ProgramFiles': path('Program Files'),
    'ProgramFiles(x86)': path('Program Files (x86)'),
  };

  Future<File> file(String relative, [String contents = 'x']) async {
    final file = File(path(relative));
    await file.parent.create(recursive: true);
    return file.writeAsString(contents);
  }

  Future<File> json(String relative, Object value) =>
      file(relative, jsonEncode(value));

  Future<Directory> directory(String relative) =>
      Directory(path(relative)).create(recursive: true);

  Future<void> dispose() => root.delete(recursive: true);
}
