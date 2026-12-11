import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Una clave del registro con sus valores de texto. Los nombres de los valores
/// van en minúsculas; el valor predeterminado se guarda como `''`.
class RegistryEntry {
  const RegistryEntry(this.key, this.values);

  /// Ruta completa, p. ej. `HKLM\SOFTWARE\EA Games\Need for Speed Heat`.
  final String key;
  final Map<String, String> values;

  /// Último tramo de la ruta (el nombre de la subclave).
  String get name => key.split(r'\').last;

  /// Primer valor no vacío de [names] (sin distinguir mayúsculas).
  String? value(List<String> names) {
    for (final name in names) {
      final value = values[name.toLowerCase()]?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  bool get hasData => values.values.any((value) => value.trim().isNotEmpty);
}

/// Lee el registro de Windows. Se inyecta en los escáneres para probarlos sin
/// tocar el registro real.
abstract class RegistryReader {
  /// La clave [path] (con prefijo `HKLM\` o `HKCU\`) y sus subclaves hasta
  /// [depth] niveles. Devuelve `null` si la clave no existe o no se puede abrir.
  Future<List<RegistryEntry>?> read(String path, {int depth = 2});
}

/// Lector real con la API de Win32. Abre las claves con la vista de 64 bits;
/// las de programas de 32 bits se consultan con su ruta `WOW6432Node`
/// explícita. A diferencia de `reg.exe`, conserva caracteres como «™».
class Win32RegistryReader implements RegistryReader {
  const Win32RegistryReader();

  static const _maxKeyName = 256;
  static const _maxValueName = 16384;
  static const _maxData = 64 * 1024;

  @override
  Future<List<RegistryEntry>?> read(String path, {int depth = 2}) async {
    if (!Platform.isWindows) return null;
    final separator = path.indexOf(r'\');
    final hiveName = (separator < 0 ? path : path.substring(0, separator))
        .toUpperCase();
    final subPath = separator < 0 ? '' : path.substring(separator + 1);
    final hive = switch (hiveName) {
      'HKLM' || 'HKEY_LOCAL_MACHINE' => HKEY_LOCAL_MACHINE,
      'HKCU' || 'HKEY_CURRENT_USER' => HKEY_CURRENT_USER,
      _ => null,
    };
    if (hive == null) return null;

    final entries = <RegistryEntry>[];
    final opened = _readKey(hive, subPath, path, depth, entries);
    return opened ? entries : null;
  }

  bool _readKey(
    HKEY parent,
    String subPath,
    String fullName,
    int depth,
    List<RegistryEntry> output,
  ) {
    final handle = calloc<Pointer<Void>>();
    final nativePath = subPath.toNativeUtf16(allocator: calloc);
    try {
      final result = RegOpenKeyEx(
        parent,
        PCWSTR(nativePath),
        0,
        KEY_READ | KEY_WOW64_64KEY,
        handle.cast<Pointer>(),
      );
      if (result.isError) return false;
      final key = HKEY(handle.value);
      try {
        output.add(RegistryEntry(fullName, _readValues(key)));
        if (depth > 0) {
          for (final child in _subKeyNames(key)) {
            _readKey(key, child, '$fullName\\$child', depth - 1, output);
          }
        }
      } finally {
        RegCloseKey(key);
      }
      return true;
    } finally {
      calloc.free(nativePath);
      calloc.free(handle);
    }
  }

  List<String> _subKeyNames(HKEY key) {
    final names = <String>[];
    final name = calloc<Uint16>(_maxKeyName).cast<Utf16>();
    final length = calloc<Uint32>();
    try {
      for (var index = 0; ; index++) {
        length.value = _maxKeyName;
        final result = RegEnumKeyEx(
          key,
          index,
          PWSTR(name),
          length,
          null,
          null,
          null,
        );
        if (result.isError) break;
        names.add(PWSTR(name).toDartString(length: length.value));
      }
    } finally {
      calloc.free(name);
      calloc.free(length);
    }
    return names;
  }

  Map<String, String> _readValues(HKEY key) {
    final values = <String, String>{};
    final name = calloc<Uint16>(_maxValueName).cast<Utf16>();
    final nameLength = calloc<Uint32>();
    final type = calloc<Uint32>();
    final data = calloc<Uint8>(_maxData);
    final dataLength = calloc<Uint32>();
    try {
      for (var index = 0; ; index++) {
        nameLength.value = _maxValueName;
        dataLength.value = _maxData;
        final result = RegEnumValue(
          key,
          index,
          PWSTR(name),
          nameLength,
          type,
          data,
          dataLength,
        );
        if (result.code == ERROR_MORE_DATA.code) continue;
        if (result.isError) break;
        final valueName = PWSTR(
          name,
        ).toDartString(length: nameLength.value).toLowerCase();
        final text = _decode(type.value, data, dataLength.value);
        if (text != null) values[valueName] = text;
      }
    } finally {
      calloc.free(name);
      calloc.free(nameLength);
      calloc.free(type);
      calloc.free(data);
      calloc.free(dataLength);
    }
    return values;
  }

  String? _decode(int type, Pointer<Uint8> data, int length) {
    if (type == REG_SZ || type == REG_EXPAND_SZ) {
      final units = data.cast<Uint16>().asTypedList(length ~/ 2);
      var end = units.length;
      final terminator = units.indexOf(0);
      if (terminator >= 0) end = terminator;
      return String.fromCharCodes(units.sublist(0, end));
    }
    if (type == REG_DWORD && length >= 4) {
      return data.cast<Uint32>().value.toString();
    }
    return null;
  }
}
