import 'package:lakra_launcher/features/library/models/game.dart';

/// Un origen de juegos instalados. Para soportar otro, implementa esta clase y
/// añádela a la lista de [GameScanner].
abstract class PlatformScanner {
  Future<List<Game>> scan();
}
