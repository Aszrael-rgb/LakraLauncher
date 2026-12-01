/// Valores pseudoaleatorios estables a partir de un texto (id de juego, etc.),
/// para que cada cartel conserve siempre su inclinación y tamaño.
class Jitter {
  Jitter(String seed) : _state = _hash(seed);

  int _state;

  static int _hash(String text) {
    var h = 2166136261;
    for (final unit in text.codeUnits) {
      h = ((h ^ unit) * 16777619) & 0x7fffffff;
    }
    return h == 0 ? 1 : h;
  }

  double next() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }

  /// Número en [min, max].
  double range(double min, double max) => min + (max - min) * next();
}
