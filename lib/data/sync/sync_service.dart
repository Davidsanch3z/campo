import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../local/database_helper.dart';
import '../remote/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiClient _apiClient = ApiClient();
  final Connectivity _connectivity = Connectivity();
  
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isSyncing = false;

  void start() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        syncPendingChanges();
      }
    });
  }

  void stop() {
    _connectivitySubscription?.cancel();
  }

  Future<void> syncPendingChanges() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final db = await _dbHelper.database;
      final pendingChanges = await db.query('sync_queue');
      print('🔄 Sincronizando: ${pendingChanges.length} cambios pendientes encontrados.');

      if (pendingChanges.isEmpty) {
        _isSyncing = false;
        print('✅ No hay cambios pendientes para sincronizar.');
        return;
      }

      // Agrupar cambios para enviarlos al endpoint batch /sync/push
      List<Map<String, dynamic>> changesToSend = [];
      for (var row in pendingChanges) {
        changesToSend.add({
          'table': row['table_name'],
          'action': row['method'],
          'endpoint': row['endpoint'],
          'data': row['body'] != null ? jsonDecode(row['body'] as String) : {},
          'client_id': row['id'],
        });
      }

      print('📤 Enviando cambios al servidor...');
      final response = await _apiClient.post('/sync/push', {'changes': changesToSend});
      print('📥 Respuesta del servidor: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        // Eliminar de la cola de sincronización
        for (var row in pendingChanges) {
          await db.delete('sync_queue', where: 'id = ?', whereArgs: [row['id']]);
        }
        print('✨ Sincronización exitosa: ${pendingChanges.length} cambios procesados.');
      } else {
        print('❌ Fallo en la sincronización. El servidor respondió con error.');
      }
    } catch (e) {
      print('Error en sincronización: $e');
    } finally {
      _isSyncing = false;
    }
  }


  // Sincronización de bajada (Pull)
  Future<void> pullFromServer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncStr = prefs.getString('last_sync_timestamp');
      
      print('📥 Solicitando datos nuevos al servidor desde: ${lastSyncStr ?? 'el principio'}');
      
      String url = '/sync/pull';
      if (lastSyncStr != null) {
        url += '?lastSync=${Uri.encodeComponent(lastSyncStr)}';
      }

      final response = await _apiClient.get(url);
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final data = body['data'];
        
        int totalRecords = 0;
        final db = await _dbHelper.database;
        
        // Ejecutar todo en un batch o transaccion para eficiencia
        await db.transaction((txn) async {
          for (String table in data.keys) {
            List records = data[table];
            for (var record in records) {
              // Usar INSERT OR REPLACE (en sqflite es conflictAlgorithm: ConflictAlgorithm.replace)
              await txn.insert(
                table, 
                record, 
                conflictAlgorithm: ConflictAlgorithm.replace
              );
              totalRecords++;
            }
          }
        });
        
        // Guardar el nuevo timestamp si el servidor lo devolvió
        if (body['timestamp'] != null) {
          await prefs.setString('last_sync_timestamp', body['timestamp']);
        }
        
        print('✅ Descarga completada: $totalRecords registros actualizados/insertados.');
      } else {
        print('❌ Error descargando datos: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error en pullFromServer: $e');
    }
  }
}
