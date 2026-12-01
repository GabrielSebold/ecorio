import 'package:ecorio/ecorio_database.dart';
import 'package:ecorio/ecorio_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('SQLite carrega materiais, pontos e campanhas do seed', () async {
    final database = EcoRioDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    final repository = SqliteEcoRioRepository(database);
    final catalog = await repository.loadCatalog();

    expect(catalog.materials, hasLength(6));
    expect(catalog.materials.first.name, 'Papel');
    expect(catalog.points, hasLength(2));
    expect(catalog.points.first.materialIds, {0, 1, 2, 3});
    expect(catalog.campaigns, hasLength(2));
    expect(catalog.campaigns.last.title, 'Eletrônicos com destino');

    await database.close();
  });
}
