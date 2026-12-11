import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/features/settings/providers/launcher_settings_provider.dart';

/// `true` mientras la ventana está a la vista. Con el popup oculto o sin foco
/// se detiene todo movimiento ambiental (fondo, ondas) para no gastar CPU.
final windowActiveProvider = StateProvider<bool>((ref) => true);

/// Las animaciones ambientales (sin función, solo vistosas) corren cuando la
/// ventana está activa y el usuario no pidió reducir animaciones.
final ambientMotionProvider = Provider<bool>(
  (ref) => ref.watch(windowActiveProvider) && !ref.watch(reduceMotionProvider),
);
