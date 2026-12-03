/// Opciones con las que se abrió el programa.
abstract final class LaunchOptions {
  /// Argumento que añade el inicio automático con Windows. El texto debe
  /// coincidir con el que comprueba `windows/runner/main.cpp`.
  static const hiddenFlag = '--minimized';
  static const portableFlag = '--lakra-portable-runtime';

  /// `true` si Windows lo abrió al iniciar sesión: arranca oculto, solo con el
  /// icono de la bandeja, hasta que se pida con el atajo o desde ese icono.
  static bool startHidden = false;
  static bool isPortable = false;
}
