import 'package:flutter_test/flutter_test.dart';
import 'package:lakra_launcher/features/library/data/scanners/game_scanner.dart';
import 'package:lakra_launcher/features/library/models/game.dart';

void main() {
  Future<List<Game>> merge(List<List<Game>> sources, [List<Game>? manual]) =>
      mergeScannedGames(sources, manual ?? const [], log: (_) {});

  const epicGame = Game(
    id: 'epic:Ok',
    name: 'Battlefield',
    platform: GamePlatform.epic,
    launchTarget: 'ns:item:Ok',
    installLocation: r'C:\Juegos\Battlefield',
  );
  const eaGame = Game(
    id: r'ea:c:\juegos\battlefield\bf.exe',
    name: 'Battlefield',
    platform: GamePlatform.ea,
    launchTarget: r'C:\Juegos\Battlefield\bf.exe',
    installLocation: r'C:\Juegos\Battlefield\',
  );

  test('un juego de EA instalado con Epic aparece una vez, con Epic', () async {
    final games = await merge([
      [epicGame],
      [eaGame],
    ]);

    expect(games.map((game) => game.id), ['epic:Ok']);
  });

  test('un juego añadido a mano tapa al detectado', () async {
    const manual = Game(
      id: r'manual:c:\juegos\battlefield\bf.exe',
      name: 'Mi Battlefield',
      platform: GamePlatform.custom,
      launchTarget: r'C:\JUEGOS\Battlefield\bf.exe',
      isManual: true,
    );

    final games = await merge(
      [
        [eaGame],
      ],
      [manual],
    );

    expect(games.map((game) => game.id), [manual.id]);
  });

  test('con el mismo id gana la última fuente', () async {
    const older = Game(
      id: 'steam:1',
      name: 'Viejo',
      platform: GamePlatform.steam,
      launchTarget: '1',
    );
    const newer = Game(
      id: 'steam:1',
      name: 'Nuevo',
      platform: GamePlatform.steam,
      launchTarget: '1',
    );

    final games = await merge([
      [older],
      [newer],
    ]);

    expect(games.single.name, 'Nuevo');
  });

  test('juegos distintos se mantienen y se ordenan por nombre', () async {
    const steam = Game(
      id: 'steam:2',
      name: 'zeta',
      platform: GamePlatform.steam,
      launchTarget: '2',
    );

    final games = await merge([
      [steam],
      [epicGame],
    ]);

    expect(games.map((game) => game.name), ['Battlefield', 'zeta']);
  });
}
