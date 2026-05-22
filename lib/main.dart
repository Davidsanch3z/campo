import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/sync/sync_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sincronización offline-first
  final syncService = SyncService();
  syncService.start();

  runApp(const ProviderScope(child: CampoApp()));
}
