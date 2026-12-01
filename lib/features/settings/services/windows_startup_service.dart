import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:win32/win32.dart';

import 'package:lakra_launcher/app/launch_options.dart';

/// Hace que Windows abra Lakra, oculto, al iniciar sesión.
///
/// Usa una tarea del Programador de tareas porque se ejecuta en cuanto se inicia
/// la sesión, antes que las aplicaciones de la clave `Run`, a las que Windows
/// retrasa. Si la tarea no se puede crear, se recurre a esa clave.
class WindowsStartupService {
  static const _runKey = r'Software\Microsoft\Windows\CurrentVersion\Run';
  static const _valueName = 'LakraLauncher';

  /// Solo en compilaciones release: los tests y `flutter run` registrarían
  /// `flutter_tester.exe` o el ejecutable de depuración.
  Future<void> register() async {
    if (!Platform.isWindows || !kReleaseMode) return;

    final executable = Platform.resolvedExecutable;
    try {
      await _registerLogonTask(executable);
      // Con la tarea creada, la entrada de Run solo duplicaría el arranque.
      _setRunValue(null);
    } catch (error) {
      debugPrint('No se pudo crear la tarea de inicio: $error');
      try {
        _setRunValue('"$executable" ${LaunchOptions.hiddenFlag}');
      } catch (fallbackError) {
        debugPrint(
          'No se pudo configurar el inicio con Windows: $fallbackError',
        );
      }
    }
  }

  Future<void> _registerLogonTask(String executable) async {
    final environment = Platform.environment;
    final userName = environment['USERNAME'];
    final domain = environment['USERDOMAIN'];
    if (userName == null || domain == null) {
      throw StateError('No se conoce el usuario de Windows');
    }
    final taskName = 'LakraLauncher ($userName)';

    // Si ya apunta a este ejecutable no se toca, para no reactivar una tarea
    // que se haya deshabilitado a mano.
    final current = await Process.run('schtasks.exe', [
      '/Query',
      '/TN',
      taskName,
      '/XML',
    ]);
    if (current.exitCode == 0 &&
        '${current.stdout}'.contains(
          '<Command>${_escapeXml(executable)}</Command>',
        )) {
      return;
    }

    final directory = await Directory.systemTemp.createTemp('lakra-task-');
    try {
      final definition = File(
        '${directory.path}${Platform.pathSeparator}task.xml',
      );
      final xml = logonTaskXml(
        user: '$domain\\$userName',
        executable: executable,
      );
      // schtasks exige UTF-16 con BOM.
      await definition.writeAsBytes([
        0xFF,
        0xFE,
        for (final unit in xml.codeUnits) ...[unit & 0xFF, unit >> 8],
      ]);
      final result = await Process.run('schtasks.exe', [
        '/Create',
        '/TN',
        taskName,
        '/XML',
        definition.path,
        '/F',
      ]);
      if (result.exitCode != 0) {
        throw ProcessException(
          'schtasks.exe',
          const ['/Create'],
          '${result.stderr}',
          result.exitCode,
        );
      }
    } finally {
      await directory.delete(recursive: true);
    }
  }

  /// Tarea sin retraso, sin permisos de administrador, con prioridad normal
  /// (la predeterminada es inferior), también con batería y sin límite de
  /// tiempo (por defecto Windows la cerraría a los tres días).
  @visibleForTesting
  static String logonTaskXml({
    required String user,
    required String executable,
  }) {
    final userId = _escapeXml(user);
    final directory = File(executable).parent.path;
    return '''
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>Abre Lakra Launcher en segundo plano al iniciar sesion.</Description>
  </RegistrationInfo>
  <Triggers>
    <LogonTrigger>
      <Enabled>true</Enabled>
      <UserId>$userId</UserId>
    </LogonTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$userId</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <StartWhenAvailable>true</StartWhenAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <Enabled>true</Enabled>
    <ExecutionTimeLimit>PT0S</ExecutionTimeLimit>
    <Priority>4</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>${_escapeXml(executable)}</Command>
      <Arguments>${LaunchOptions.hiddenFlag}</Arguments>
      <WorkingDirectory>${_escapeXml(directory)}</WorkingDirectory>
    </Exec>
  </Actions>
</Task>
''';
  }

  static String _escapeXml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  /// Escribe la entrada de `Run`, o la borra si [command] es `null`.
  void _setRunValue(String? command) {
    final registryPath = _runKey.toNativeUtf16(allocator: calloc);
    final valueName = _valueName.toNativeUtf16(allocator: calloc);
    final registryHandle = calloc<Pointer<Void>>();
    final value = command?.toNativeUtf16(allocator: calloc);
    var registryKeyOpened = false;
    late HKEY registryKey;

    try {
      final createResult = RegCreateKeyEx(
        HKEY_CURRENT_USER,
        PCWSTR(registryPath),
        null,
        REG_OPTION_NON_VOLATILE,
        KEY_SET_VALUE,
        null,
        registryHandle.cast<Pointer>(),
        null,
      );
      if (createResult.isError) {
        throw WindowsException(createResult.toHRESULT());
      }

      registryKey = HKEY(registryHandle.value);
      registryKeyOpened = true;
      if (value != null) {
        final result = RegSetValueEx(
          registryKey,
          PCWSTR(valueName),
          REG_SZ,
          value.cast<Uint8>(),
          (value.length + 1) * sizeOf<Uint16>(),
        );
        if (result.isError) throw WindowsException(result.toHRESULT());
      } else {
        final result = RegDeleteValue(registryKey, PCWSTR(valueName));
        if (result.isError && result.code != ERROR_FILE_NOT_FOUND) {
          throw WindowsException(result.toHRESULT());
        }
      }
    } finally {
      if (registryKeyOpened) RegCloseKey(registryKey);
      if (value != null) calloc.free(value);
      calloc.free(registryHandle);
      calloc.free(valueName);
      calloc.free(registryPath);
    }
  }
}
