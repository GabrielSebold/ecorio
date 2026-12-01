import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

export 'database_factory_setup_stub.dart'
    if (dart.library.html) 'database_factory_setup_web.dart'
    show setupDatabaseFactory;

class EcoRioDatabase {
  EcoRioDatabase({DatabaseFactory? factory, this.databasePath})
    : _factory = factory ?? databaseFactory;

  static const dbName = 'ecorio.db';
  static const version = 1;

  final DatabaseFactory _factory;
  final String? databasePath;
  Database? _db;

  Future<Database> open() async {
    if (_db != null) return _db!;
    final path = databasePath ?? p.join(await getDatabasesPath(), dbName);
    _db = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) => _createAndSeed(db),
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
      ),
    );
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _createAndSeed(Database db) async {
    await db.execute('''
      CREATE TABLE materials (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        examples TEXT NOT NULL,
        guidance TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE collection_points (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        materials_label TEXT NOT NULL,
        address_hours TEXT NOT NULL,
        note TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE point_materials (
        point_id INTEGER NOT NULL,
        material_id INTEGER NOT NULL,
        PRIMARY KEY (point_id, material_id),
        FOREIGN KEY (point_id) REFERENCES collection_points(id) ON DELETE CASCADE,
        FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE campaigns (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        schedule_label TEXT NOT NULL
      )
    ''');

    const commonGuidance =
        'Identifique o material e confirme as condições de recebimento com o serviço de coleta local. Materiais contaminados ou quebrados precisam de orientação específica.';
    const specialGuidance =
        'Busque pontos especializados e confirme os tipos de resíduos aceitos. A plataforma Penso, Logo Destino, do IMA/SC, permite pesquisar por município e tipo de resíduo.';

    final materials = <Map<String, Object?>>[
      {
        'id': 0,
        'name': 'Papel',
        'examples': 'Jornais, caixas e papelão',
        'guidance': commonGuidance,
        'icon_key': 'description_outlined',
        'sort_order': 0,
      },
      {
        'id': 1,
        'name': 'Plástico',
        'examples': 'Garrafas e embalagens',
        'guidance': commonGuidance,
        'icon_key': 'water_drop_outlined',
        'sort_order': 1,
      },
      {
        'id': 2,
        'name': 'Vidro',
        'examples': 'Garrafas e potes',
        'guidance': commonGuidance,
        'icon_key': 'wine_bar_outlined',
        'sort_order': 2,
      },
      {
        'id': 3,
        'name': 'Metal',
        'examples': 'Latas e embalagens metálicas',
        'guidance': commonGuidance,
        'icon_key': 'inventory_2_outlined',
        'sort_order': 3,
      },
      {
        'id': 4,
        'name': 'Eletrônicos',
        'examples': 'Cabos e equipamentos',
        'guidance': specialGuidance,
        'icon_key': 'devices_outlined',
        'sort_order': 4,
      },
      {
        'id': 5,
        'name': 'Pilhas e baterias',
        'examples': 'Pilhas e baterias portáteis',
        'guidance': specialGuidance,
        'icon_key': 'battery_charging_full_outlined',
        'sort_order': 5,
      },
    ];

    final batch = db.batch();
    for (final material in materials) {
      batch.insert('materials', material);
    }

    batch.insert('collection_points', {
      'id': 0,
      'name': 'Ponto demonstrativo 1',
      'materials_label': 'papel, plástico, vidro e metal',
      'address_hours': 'Endereço e horário: ainda não cadastrados.',
      'note':
          'A equipe confirmará os dados com os responsáveis antes de publicar locais reais.',
      'latitude': -27.2140,
      'longitude': -49.6430,
    });
    batch.insert('collection_points', {
      'id': 1,
      'name': 'Ponto demonstrativo 2',
      'materials_label': 'papel, plástico, vidro e metal',
      'address_hours': 'Endereço e horário: ainda não cadastrados.',
      'note':
          'A equipe confirmará os dados com os responsáveis antes de publicar locais reais.',
      'latitude': -27.2180,
      'longitude': -49.6360,
    });

    for (final pointId in [0, 1]) {
      for (final materialId in [0, 1, 2, 3]) {
        batch.insert('point_materials', {
          'point_id': pointId,
          'material_id': materialId,
        });
      }
    }

    batch.insert('campaigns', {
      'id': 0,
      'title': 'Dia de separar e aprender',
      'description':
          'Proposta de encontro educativo sobre os materiais do dia a dia.',
      'schedule_label': 'Data e local a definir',
    });
    batch.insert('campaigns', {
      'id': 1,
      'title': 'Eletrônicos com destino',
      'description':
          'Proposta de ação para divulgar pontos especializados de recebimento.',
      'schedule_label': 'Data e local a definir',
    });

    await batch.commit(noResult: true);
  }
}
