import 'dart:io';

import 'package:flutter/foundation.dart';

/// Diagnóstico de un escáner: qué rutas y claves consultó y por qué descartó
/// cada entrada. Se escribe con [debugPrint] (visible en `flutter run` o con la
/// app abierta desde una consola) y se guarda en [entries] para las pruebas.
///
/// Las rutas se acortan para no volcar el nombre del usuario: la carpeta del
/// perfil se muestra como `%USERPROFILE%`. Nunca se registran valores de
/// configuración, solo rutas, nombres de claves y el motivo.
class ScanLog {
  ScanLog(this.source, {Map<String, String>? environment, this.sink})
    : _profile = _profileOf(environment ?? Platform.environment);

  final String source;

  /// Destino alternativo de los mensajes (las pruebas lo usan para no ensuciar
  /// la salida). Si es nulo se usa [debugPrint].
  final void Function(String message)? sink;

  final String? _profile;
  final List<String> entries = [];

  static String? _profileOf(Map<String, String> environment) {
    for (final entry in environment.entries) {
      if (entry.key.toUpperCase() == 'USERPROFILE' && entry.value.isNotEmpty) {
        return entry.value;
      }
    }
    return null;
  }

  /// Algo que se consultó (una carpeta, una clave) y lo que se obtuvo.
  void checked(String what, String result) =>
      _write('consultado $what: $result');

  /// Una entrada que no se convierte en juego, con el motivo.
  void skipped(String what, String reason) =>
      _write('descartado $what: $reason');

  /// Un juego añadido y de dónde salió.
  void found(String name, String origin) =>
      _write('encontrado "$name" ($origin)');

  void error(String what, Object error) =>
      _write('error en $what: ${error.runtimeType}');

  /// Ruta o texto sin la carpeta del perfil del usuario.
  String redact(String text) {
    final profile = _profile;
    if (profile == null) return text;
    final index = text.toLowerCase().indexOf(profile.toLowerCase());
    if (index < 0) return text;
    return text.replaceRange(index, index + profile.length, '%USERPROFILE%');
  }

  void _write(String message) {
    final line = redact(message);
    entries.add(line);
    final output = sink;
    if (output != null) {
      output('[Lakra $source] $line');
    } else {
      debugPrint('[Lakra $source] $line');
    }
  }
}
