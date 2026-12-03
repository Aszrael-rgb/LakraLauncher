/// Catálogos que se pueden elegir en la tienda, en el orden de sus botones.
/// El texto, la pista y la inclinación de cada botón se definen aquí.
enum CatalogChoice {
  steam(label: 'STEAM', tooltip: 'Catálogo de Steam', angle: -0.03),
  gog(label: 'GOG', tooltip: 'Catálogo local de GOG', angle: 0.01),
  steamRip(label: 'STEAMRIP', tooltip: 'Catálogo de SteamRip', angle: -0.02),
  steamUnlocked(
    label: 'STEAMUNLOCKED',
    tooltip: 'Catálogo de SteamUnlocked',
    angle: 0.02,
  ),
  piviGames(label: 'PIVIGAMES', tooltip: 'Catálogo de PiviGames', angle: -0.01);

  const CatalogChoice({
    required this.label,
    required this.tooltip,
    required this.angle,
  });

  final String label;
  final String tooltip;
  final double angle;
}
