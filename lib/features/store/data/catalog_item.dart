/// Entrada de catálogo: solo metadatos públicos, sin enlaces de descarga.
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.title,
    required this.url,
    this.coverUrl,
    this.subtitle,
  });

  final String id;
  final String title;
  final Uri url;
  final Uri? coverUrl;
  final String? subtitle;
}
