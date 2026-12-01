import 'catalog_item.dart';

export 'catalog_item.dart';

/// Origen de un catálogo de juegos. Cambiar de origen es cambiar de
/// implementación o de URL; la interfaz no depende de ningún sitio concreto.
abstract class CatalogSource {
  String get name;
  Future<List<CatalogItem>> fetch({String query = ''});
  void close() {}
}

/// Tiempo máximo de espera de cualquier petición del catálogo.
const catalogTimeout = Duration(seconds: 45);
