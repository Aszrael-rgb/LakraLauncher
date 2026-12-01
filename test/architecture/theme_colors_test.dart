import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Un color escrito a mano: `Color(0x…)`, `Color.fromARGB(…)` o `Colors.red`.
/// `Colors.transparent` se permite porque no es una decisión de diseño.
final _hardcodedColor = RegExp(
  r'\bColor(\.from\w+)?\(\s*(0x|\d|$)|\bColors\.(?!transparent\b)\w+',
);

void main() {
  test('los colores solo se definen en lib/theme/', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll('\\', '/');
      if (path.startsWith('lib/theme/')) continue;

      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        if (_hardcodedColor.hasMatch(code)) {
          offenders.add('$path:${i + 1}: ${lines[i].trim()}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Mueve estos colores a lib/theme/ (ver docs/GUIA.md):\n'
          '${offenders.join('\n')}',
    );
  });
}
