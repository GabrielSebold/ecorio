import 'package:sqflite/sqflite.dart';

import 'ecorio_database.dart';
import 'models.dart';

abstract class EcoRioRepository {
  Future<EcoRioCatalog> loadCatalog();
}

class SqliteEcoRioRepository implements EcoRioRepository {
  SqliteEcoRioRepository(this._database);

  final EcoRioDatabase _database;

  @override
  Future<EcoRioCatalog> loadCatalog() async {
    final db = await _database.open();
    final materials = (await db.query(
      'materials',
      orderBy: 'sort_order ASC',
    )).map(MaterialGuide.fromMap).toList();

    final pointRows = await db.query('collection_points', orderBy: 'id ASC');
    final links = await db.query('point_materials');
    final materialsByPoint = <int, Set<int>>{};
    for (final link in links) {
      final pointId = link['point_id'] as int;
      final materialId = link['material_id'] as int;
      materialsByPoint.putIfAbsent(pointId, () => {}).add(materialId);
    }

    final points = pointRows
        .map(
          (row) => CollectionPoint.fromMap(
            row,
            materialIds: materialsByPoint[row['id'] as int] ?? const {},
          ),
        )
        .toList();

    final campaigns = (await db.query(
      'campaigns',
      orderBy: 'id ASC',
    )).map(Campaign.fromMap).toList();

    return EcoRioCatalog(
      materials: materials,
      points: points,
      campaigns: campaigns,
    );
  }
}

class MemoryEcoRioRepository implements EcoRioRepository {
  MemoryEcoRioRepository([EcoRioCatalog? catalog])
    : _catalog = catalog ?? demoCatalog;

  final EcoRioCatalog _catalog;

  @override
  Future<EcoRioCatalog> loadCatalog() async => _catalog;
}

const commonGuidance =
    'Identifique o material e confirme as condições de recebimento com o serviço de coleta local. Materiais contaminados ou quebrados precisam de orientação específica.';
const specialGuidance =
    'Busque pontos especializados e confirme os tipos de resíduos aceitos. A plataforma Penso, Logo Destino, do IMA/SC, permite pesquisar por município e tipo de resíduo.';

final demoCatalog = EcoRioCatalog(
  materials: const [
    MaterialGuide(
      id: 0,
      name: 'Papel',
      examples: 'Jornais, caixas e papelão',
      guidance: commonGuidance,
      iconKey: 'description_outlined',
      sortOrder: 0,
    ),
    MaterialGuide(
      id: 1,
      name: 'Plástico',
      examples: 'Garrafas e embalagens',
      guidance: commonGuidance,
      iconKey: 'water_drop_outlined',
      sortOrder: 1,
    ),
    MaterialGuide(
      id: 2,
      name: 'Vidro',
      examples: 'Garrafas e potes',
      guidance: commonGuidance,
      iconKey: 'wine_bar_outlined',
      sortOrder: 2,
    ),
    MaterialGuide(
      id: 3,
      name: 'Metal',
      examples: 'Latas e embalagens metálicas',
      guidance: commonGuidance,
      iconKey: 'inventory_2_outlined',
      sortOrder: 3,
    ),
    MaterialGuide(
      id: 4,
      name: 'Eletrônicos',
      examples: 'Cabos e equipamentos',
      guidance: specialGuidance,
      iconKey: 'devices_outlined',
      sortOrder: 4,
    ),
    MaterialGuide(
      id: 5,
      name: 'Pilhas e baterias',
      examples: 'Pilhas e baterias portáteis',
      guidance: specialGuidance,
      iconKey: 'battery_charging_full_outlined',
      sortOrder: 5,
    ),
  ],
  points: [
    CollectionPoint(
      id: 0,
      name: 'Ponto demonstrativo 1',
      materialsLabel: 'papel, plástico, vidro e metal',
      addressHours: 'Endereço e horário: ainda não cadastrados.',
      note:
          'A equipe confirmará os dados com os responsáveis antes de publicar locais reais.',
      latitude: -27.2140,
      longitude: -49.6430,
      materialIds: const {0, 1, 2, 3},
    ),
    CollectionPoint(
      id: 1,
      name: 'Ponto demonstrativo 2',
      materialsLabel: 'papel, plástico, vidro e metal',
      addressHours: 'Endereço e horário: ainda não cadastrados.',
      note:
          'A equipe confirmará os dados com os responsáveis antes de publicar locais reais.',
      latitude: -27.2180,
      longitude: -49.6360,
      materialIds: const {0, 1, 2, 3},
    ),
  ],
  campaigns: const [
    Campaign(
      id: 0,
      title: 'Dia de separar e aprender',
      description:
          'Proposta de encontro educativo sobre os materiais do dia a dia.',
      scheduleLabel: 'Data e local a definir',
    ),
    Campaign(
      id: 1,
      title: 'Eletrônicos com destino',
      description:
          'Proposta de ação para divulgar pontos especializados de recebimento.',
      scheduleLabel: 'Data e local a definir',
    ),
  ],
);

Future<EcoRioRepository> createDefaultRepository({
  DatabaseFactory? factory,
  String? databasePath,
}) async {
  await setupDatabaseFactory();
  final database = EcoRioDatabase(
    factory: factory,
    databasePath: databasePath,
  );
  await database.open();
  return SqliteEcoRioRepository(database);
}
