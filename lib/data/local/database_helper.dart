import 'dart:io';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    // Inicializar FFI si estamos en Windows/Linux/Mac
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'campoapp');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    // Tabla de Sincronización (Sync Queue)
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        endpoint TEXT NOT NULL,
        method TEXT NOT NULL,
        body TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla Cattle
    await db.execute('''
      CREATE TABLE cattle (
        id TEXT PRIMARY KEY,
        code TEXT NOT NULL UNIQUE,
        species TEXT NOT NULL,
        breed TEXT NOT NULL,
        sex TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        weight REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL,
        lot TEXT,
        photo_url TEXT,
        notes TEXT,
        sync_status TEXT DEFAULT 'synced',
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla Palm Lots
    await db.execute('''
      CREATE TABLE palm_lots (
        id TEXT PRIMARY KEY,
        lot_number TEXT NOT NULL UNIQUE,
        hectares REAL NOT NULL,
        plant_count INTEGER NOT NULL,
        variety TEXT,
        planting_date TEXT,
        status TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla Harvests
    await db.execute('''
      CREATE TABLE harvests (
        id TEXT PRIMARY KEY,
        lot_id TEXT NOT NULL,
        date TEXT NOT NULL,
        tons REAL NOT NULL,
        quality TEXT,
        workers INTEGER,
        notes TEXT,
        sync_status TEXT DEFAULT 'synced',
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla Transactions
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        payment_method TEXT,
        reference TEXT,
        sync_status TEXT DEFAULT 'synced',
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla Tasks
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        assigned_to TEXT,
        area TEXT NOT NULL,
        priority TEXT NOT NULL,
        status TEXT NOT NULL,
        due_date TEXT,
        sync_status TEXT DEFAULT 'synced',
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  // --- Métodos Genéricos ---
  
  Future<int> insert(String table, Map<String, dynamic> data) async {
    Database db = await database;
    return await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    Database db = await database;
    return await db.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> data) async {
    Database db = await database;
    return await db.update(table, data, where: 'id = ?', whereArgs: [data['id']]);
  }

  Future<int> delete(String table, String id) async {
    Database db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }


  // --- Métodos para la Cola de Sincronización ---

  Future<void> addToSyncQueue(String tableName, String endpoint, String method, Map<String, dynamic>? body) async {
    Database db = await database;
    await db.insert('sync_queue', {
      'table_name': tableName,
      'endpoint': endpoint,
      'method': method,
      'body': body != null ? jsonEncode(body) : null,
    });
  }
}
