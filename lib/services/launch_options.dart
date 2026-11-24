/// Opciones con las que se abrió el programa.
abstract final class LaunchOptions {
  /// Argumento que añade el inicio automático con Windows.
  static const minimizedFlag = '--minimized';

  /// `true` si Windows lo abrió al iniciar sesión: arranca minimizado en la
  /// barra de tareas en lugar de saltar a primer plano.
  static bool startMinimized = false;
}
