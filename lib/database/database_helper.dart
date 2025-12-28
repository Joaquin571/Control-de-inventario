import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tipo_inventario.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  // ─────────────────────────
  // DB INIT
  // ─────────────────────────
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'activos.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await _crearTablaActivos(db);
        await _crearTablasRevision(db);
        await _datosIniciales(db);
      },
    );
  }

  // ─────────────────────────
  // TABLAS
  // ─────────────────────────
  Future<void> _crearTablaActivos(Database db) async {
    await db.execute('''
      CREATE TABLE activos (
        codigo TEXT PRIMARY KEY,
        tipo TEXT,
        categoria TEXT,
        descripcion TEXT,
        ubicacion TEXT,
        estado TEXT
      )
    ''');
  }

  Future<void> _crearTablasRevision(Database db) async {
    await db.execute('''
      CREATE TABLE revisiones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        area_sector TEXT,
        fecha_inicio INTEGER,
        fecha_fin INTEGER,
        estado TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE revision_detalle (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        revision_id INTEGER,
        activo_codigo TEXT,
        resultado TEXT,
        fecha INTEGER
      )
    ''');
  }

  // ─────────────────────────
  // DATOS DE PRUEBA
  // ─────────────────────────
  Future<void> _datosIniciales(Database db) async {
    await db.insert('activos', {
      'codigo': 'MOB-SILLA-001',
      'tipo': 'Mobiliario',
      'categoria': 'Silla',
      'descripcion': 'Silla oficina negra',
      'ubicacion': 'U29-S03-301',
      'estado': 'Operativa',
    });

    await db.insert('activos', {
      'codigo': 'MOB-SILLA-002',
      'tipo': 'Mobiliario',
      'categoria': 'Silla',
      'descripcion': 'Silla oficina azul',
      'ubicacion': 'U29-S03-302',
      'estado': 'Operativa',
    });

    await db.insert('activos', {
      'codigo': 'MOB-ESCR-001',
      'tipo': 'Mobiliario',
      'categoria': 'Escritorio',
      'descripcion': 'Escritorio madera clara',
      'ubicacion': 'U29-S03-301',
      'estado': 'Operativo',
    });
  }

  // ─────────────────────────
  // ACTIVOS
  // ─────────────────────────
  Future<Map<String, dynamic>?> buscarActivo(String codigo) async {
    final db = await database;
    final res = await db.query(
      'activos',
      where: 'codigo = ?',
      whereArgs: [codigo],
    );
    return res.isNotEmpty ? res.first : null;
  }

  // ─────────────────────────
  // OFICINAS (USADA POR OficinaScreen)
  // ─────────────────────────
  Future<List<String>> obtenerOficinas(
    String unidad,
    String sector,
    TipoInventario tipo,
  ) async {
    final db = await database;

    final res = await db.rawQuery(
      '''
      SELECT DISTINCT substr(ubicacion, -3) AS oficina
      FROM activos
      WHERE ubicacion LIKE ?
      ORDER BY oficina
      ''',
      ['$unidad-$sector-%'],
    );

    return res.map((e) => e['oficina'] as String).toList();
  }

  // ─────────────────────────
  // REVISIONES
  // ─────────────────────────
  Future<int> crearRevision(String areaSector) async {
    final db = await database;
    return db.insert('revisiones', {
      'area_sector': areaSector,
      'fecha_inicio': DateTime.now().millisecondsSinceEpoch,
      'estado': 'EN_PROCESO',
    });
  }

  Future<void> registrarDetalleRevision({
    required int revisionId,
    required String activoCodigo,
    required String resultado,
  }) async {
    final db = await database;

    final existe = await db.query(
      'revision_detalle',
      where: 'revision_id = ? AND activo_codigo = ?',
      whereArgs: [revisionId, activoCodigo],
    );

    if (existe.isNotEmpty) return;

    await db.insert('revision_detalle', {
      'revision_id': revisionId,
      'activo_codigo': activoCodigo,
      'resultado': resultado,
      'fecha': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<Map<String, int>> obtenerResumenRevision(int revisionId) async {
  final db = await database;

  final totalResult = await db.rawQuery(
    'SELECT COUNT(*) as total FROM revision_detalle WHERE revision_id = ?',
    [revisionId],
  );

  final okResult = await db.rawQuery(
    '''
    SELECT COUNT(*) as total
    FROM revision_detalle
    WHERE revision_id = ? AND resultado = 'OK'
    ''',
    [revisionId],
  );

  final noCorrespondeResult = await db.rawQuery(
    '''
    SELECT COUNT(*) as total
    FROM revision_detalle
    WHERE revision_id = ? AND resultado = 'NO_CORRESPONDE'
    ''',
    [revisionId],
  );

  return {
    'total': totalResult.first['total'] as int,
    'ok': okResult.first['total'] as int,
    'no_corresponde': noCorrespondeResult.first['total'] as int,
  };
}


  Future<int> contarActivosEsperados(String areaSector) async {
    final db = await database;
    final r = await db.rawQuery(
      'SELECT COUNT(*) as total FROM activos WHERE ubicacion LIKE ?',
      ['$areaSector%'],
    );
    return r.first['total'] as int;
  }

  Future<List<Map<String, dynamic>>> obtenerFaltantes(
      int revisionId, String areaSector) async {
    final db = await database;
    return db.rawQuery('''
      SELECT * FROM activos
      WHERE ubicacion LIKE ?
      AND codigo NOT IN (
        SELECT activo_codigo FROM revision_detalle WHERE revision_id = ?
      )
    ''', ['$areaSector%', revisionId]);
  }

  Future<void> finalizarRevisionCompleta(int revisionId) async {
    final db = await database;
    await db.update(
      'revisiones',
      {
        'estado': 'FINALIZADA',
        'fecha_fin': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [revisionId],
    );
  }

  Future<List<Map<String, dynamic>>> obtenerDatosExportacion(
      int revisionId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT 
        r.id AS revision,
        r.area_sector,
        a.codigo,
        a.descripcion,
        a.ubicacion,
        rd.resultado,
        rd.fecha
      FROM revision_detalle rd
      JOIN activos a ON a.codigo = rd.activo_codigo
      JOIN revisiones r ON r.id = rd.revision_id
      WHERE r.id = ?
      ORDER BY rd.fecha
    ''', [revisionId]);
  }
}
