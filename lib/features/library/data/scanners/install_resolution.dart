import 'dart:io';

/// Utilidades compartidas por los escáneres para validar rutas y elegir el
/// ejecutable de un juego sin recorrer discos enteros.

/// Valor de una variable de entorno sin distinguir mayúsculas.
String? environmentValue(Map<String, String> environment, String name) {
  final wanted = name.toLowerCase();
  for (final entry in environment.entries) {
    if (entry.key.toLowerCase() == wanted && entry.value.trim().isNotEmpty) {
      return entry.value.trim();
    }
  }
  return null;
}

/// Sustituye `%VARIABLE%` por su valor; deja intactas las que no existen.
String expandEnvironment(String value, Map<String, String> environment) {
  return value.replaceAllMapped(RegExp(r'%([^%]+)%'), (match) {
    return environmentValue(environment, match.group(1)!) ?? match.group(0)!;
  });
}

/// Limpia una ruta leída de un registro o manifiesto: comillas, barras de
/// Unix, barras finales y variables de entorno. Devuelve `null` si no parece
/// una ruta absoluta de Windows (una ruta relativa no es fiable).
String? cleanWindowsPath(String? raw, Map<String, String> environment) {
  if (raw == null) return null;
  var path = expandEnvironment(raw.trim(), environment).replaceAll('"', '');
  path = path.replaceAll('/', r'\').trim();
  while (path.length > 3 && path.endsWith(r'\')) {
    path = path.substring(0, path.length - 1);
  }
  final isAbsolute =
      RegExp(r'^[a-zA-Z]:\\').hasMatch(path) || path.startsWith(r'\\');
  return isAbsolute ? path : null;
}

/// Une una carpeta y un tramo relativo con `\`.
String joinWindowsPath(String directory, String child) {
  final base = directory.endsWith(r'\')
      ? directory.substring(0, directory.length - 1)
      : directory;
  final rest = child.replaceAll('/', r'\');
  return rest.startsWith(r'\') ? '$base$rest' : '$base\\$rest';
}

/// Último tramo de una ruta.
String baseName(String path) {
  final parts = path.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty);
  return parts.isEmpty ? path : parts.last;
}

/// Ruta canónica en minúsculas para comparar: resuelve nombres cortos 8.3
/// (`C:\PROGRA~2\...`) y enlaces. Si no existe, normaliza el texto.
Future<String> canonicalKey(String path) async {
  var resolved = path;
  try {
    resolved = await FileSystemEntity.isDirectory(path)
        ? await Directory(path).resolveSymbolicLinks()
        : await File(path).resolveSymbolicLinks();
  } on FileSystemException {
    resolved = path;
  }
  resolved = resolved.replaceAll('/', r'\');
  if (resolved.startsWith(r'\\?\')) resolved = resolved.substring(4);
  while (resolved.length > 3 && resolved.endsWith(r'\')) {
    resolved = resolved.substring(0, resolved.length - 1);
  }
  return resolved.toLowerCase();
}

/// Ruta larga real (sin nombres 8.3) si existe; si no, la misma.
Future<String> longPath(String path) async {
  try {
    var resolved = await FileSystemEntity.isDirectory(path)
        ? await Directory(path).resolveSymbolicLinks()
        : await File(path).resolveSymbolicLinks();
    if (resolved.startsWith(r'\\?\')) resolved = resolved.substring(4);
    return resolved;
  } on FileSystemException {
    return path;
  }
}

/// Palabras que delatan un ejecutable auxiliar: lanzadores, instaladores,
/// desinstaladores, reportadores de errores, antitrampas, redistribuibles...
const _helperFragments = [
  'unins',
  'uninst',
  'setup',
  'install',
  'crashreport',
  'crashhandler',
  'crashpad',
  'crashsender',
  'bugreport',
  'errorreport',
  'reporter',
  'updater',
  'autoupdate',
  'patcher',
  'launcher',
  'redist',
  'dxsetup',
  'directx',
  'dotnet',
  'anticheat',
  'battleye',
  'cleanup',
  'touchup',
  'helper',
  'activation',
  'eadesktop',
  'eaapp',
  'eaconnect',
  'eabackground',
  'originclient',
  'originweb',
  'originthin',
  'epicgameslauncher',
  'epicwebhelper',
  'service',
  'cefprocess',
  'webview',
  'benchmark',
  'prereq',
];

/// Si el archivo es un ejecutable auxiliar y no el juego.
bool isHelperExecutable(String path) {
  final stem = baseName(path).toLowerCase().replaceAll(RegExp(r'\.exe$'), '');
  if (_helperFragments.any(stem.contains)) return true;
  // `nfs_inst.exe`, `game-inst.exe`: abreviatura de instalador.
  return RegExp(r'(^|[_\-. ])inst($|[_\-. ])').hasMatch(stem) ||
      stem.endsWith('_inst');
}

String _alphanumeric(String text) =>
    text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

String _initials(String text) => text
    .toLowerCase()
    .split(RegExp(r'[^a-z0-9]+'))
    .where((word) => word.isNotEmpty)
    .map((word) => RegExp(r'^\d+$').hasMatch(word) ? word : word[0])
    .join();

/// Cuánto se parece el nombre de un ejecutable al del juego: 3 si contiene el
/// nombre completo o sus iniciales (`NFSC.exe` ↔ «Need for Speed Carbono»),
/// 2 si coincide con alguna de las [hints] (nombre de carpeta, de clave...),
/// 1 si no se parece, -1 si es auxiliar.
int executableScore(String path, String name, [List<String> hints = const []]) {
  if (isHelperExecutable(path)) return -1;
  final file = _alphanumeric(
    baseName(path).replaceAll(RegExp(r'\.exe$', caseSensitive: false), ''),
  );
  if (file.isEmpty) return 1;
  final normalizedName = _alphanumeric(name);
  if (normalizedName.isNotEmpty &&
      (file.contains(normalizedName) || normalizedName.contains(file))) {
    // Un ejecutable de 1-2 letras contenido en el nombre no dice nada.
    if (file.length >= 3 || file == normalizedName) return 3;
  }
  final initials = _initials(name);
  if (initials.length >= 2 && file == initials) return 3;
  for (final hint in hints) {
    final normalizedHint = _alphanumeric(hint);
    if (normalizedHint.length < 3) continue;
    if (file.contains(normalizedHint) || normalizedHint.contains(file)) {
      if (file.length >= 3) return 2;
    }
    final hintInitials = _initials(hint);
    if (hintInitials.length >= 2 && file == hintInitials) return 2;
  }
  return 1;
}

/// Subcarpetas habituales donde los juegos guardan su ejecutable. Se miran
/// solo estas, sin recorrer la carpeta entera.
const _executableSubfolders = [
  '',
  'bin',
  'Bin',
  'x64',
  'bin_x64',
  r'Bin\x64',
  'Binaries',
  r'Binaries\Win64',
  'Game',
];

/// Ejecutables directos de [directory] y de unas pocas subcarpetas conocidas.
Future<List<String>> listCandidateExecutables(String directory) async {
  final found = <String>[];
  for (final subfolder in _executableSubfolders) {
    final folder = subfolder.isEmpty
        ? directory
        : joinWindowsPath(directory, subfolder);
    try {
      await for (final entry in Directory(folder).list(followLinks: false)) {
        if (entry is File && entry.path.toLowerCase().endsWith('.exe')) {
          found.add(entry.path);
        }
      }
    } on FileSystemException {
      continue;
    }
  }
  return found;
}

/// Resultado de elegir un ejecutable en una carpeta.
class ExecutableChoice {
  const ExecutableChoice(this.path, this.reason);

  /// `null` si no se pudo elegir con fiabilidad.
  final String? path;
  final String reason;
}

/// Elige el ejecutable del juego en [directory]. Solo acepta uno que se
/// parezca al nombre o, si no, el único ejecutable no auxiliar. Con varios
/// candidatos igual de dudosos no elige ninguno.
Future<ExecutableChoice> chooseExecutable(
  String directory,
  String name, [
  List<String> hints = const [],
]) async {
  final executables = await listCandidateExecutables(directory);
  if (executables.isEmpty) {
    return const ExecutableChoice(null, 'la carpeta no tiene ejecutables');
  }
  final games = executables.where((path) => !isHelperExecutable(path)).toList();
  if (games.isEmpty) {
    return ExecutableChoice(
      null,
      'solo hay ejecutables auxiliares (${executables.length})',
    );
  }
  games.sort(
    (left, right) => executableScore(
      right,
      name,
      hints,
    ).compareTo(executableScore(left, name, hints)),
  );
  final best = games.first;
  final bestScore = executableScore(best, name, hints);
  if (bestScore >= 2) {
    final tied = games
        .where((path) => executableScore(path, name, hints) == bestScore)
        .toList();
    if (tied.length == 1) {
      return ExecutableChoice(best, 'coincide con el nombre');
    }
    // Varios iguales: el de la carpeta raíz gana si es único allí.
    final atRoot = tied
        .where((path) => File(path).parent.path == Directory(directory).path)
        .toList();
    if (atRoot.length == 1) {
      return ExecutableChoice(atRoot.first, 'coincide con el nombre');
    }
    return ExecutableChoice(
      null,
      '${tied.length} ejecutables coinciden por igual con el nombre',
    );
  }
  if (games.length == 1) {
    return ExecutableChoice(best, 'único ejecutable que no es auxiliar');
  }
  return ExecutableChoice(
    null,
    '${games.length} ejecutables posibles y ninguno coincide con el nombre',
  );
}
