enum GamepadAction {
  up,
  down,
  left,
  right,
  accept,
  back,
  keyboard,
  leftShoulder,
  rightShoulder,
  bigPicture,
}

/// Reparte las pulsaciones del mando: atiende primero quien se registró al
/// final (el diálogo o la pantalla de encima).
class GamepadInput {
  GamepadInput._();

  static final List<_GamepadListener> _listeners = [];

  static void register(
    Object owner,
    bool Function(GamepadAction action) onAction,
  ) {
    unregister(owner);
    _listeners.add(_GamepadListener(owner, onAction));
  }

  static void unregister(Object owner) {
    _listeners.removeWhere((listener) => identical(listener.owner, owner));
  }

  static void dispatch(String action) {
    final parsed = GamepadAction.values.where((value) => value.name == action);
    if (parsed.isEmpty) return;

    for (final listener in _listeners.reversed) {
      if (listener.onAction(parsed.first)) break;
    }
  }
}

class _GamepadListener {
  const _GamepadListener(this.owner, this.onAction);

  final Object owner;
  final bool Function(GamepadAction action) onAction;
}
