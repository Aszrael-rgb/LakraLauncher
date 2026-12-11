/// Opciones con las que se abrió el programa.
abstract final class LaunchOptions {
  /// Argumento que añade el inicio automático con Windows. El texto debe
  /// coincidir con el que comprueba `windows/runner/main.cpp`.
  static const hiddenFlag = '--minimized';
  static const portableFlag = '--lakra-portable-runtime';

  /// El .exe portable añade su propia ruta con este prefijo, para que una
  /// actualización pueda reemplazarlo (ver `tool/portable/LakraPortable.cs`).
  static const portableExePrefix = '--lakra-portable-exe=';

  /// `true` si Windows lo abrió al iniciar sesión: arranca oculto, solo con el
  /// icono de la bandeja, hasta que se pida con el atajo o desde ese icono.
  static bool startHidden = false;
  static bool isPortable = false;
  static String? portableExePath;

  /// Ruta del .exe portable que abrió el programa, si la indicó.
  static String? portableExeFrom(List<String> args) {
    for (final arg in args) {
      if (arg.startsWith(portableExePrefix)) {
        final path = arg.substring(portableExePrefix.length).trim();
        return path.isEmpty ? null : path;
      }
    }
    return null;
  }
}
