import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../data/remote/api_client.dart';

import '../../domain/entities/cattle.dart' as domain;
import '../../domain/entities/health_record.dart' as hr;
import '../../data/repositories/cattle_repository_impl.dart';

final cattleRepositoryProvider = Provider((ref) => CattleRepositoryImpl());

final cattleListProvider = StreamProvider.autoDispose<List<domain.Cattle>>((ref) {
  final repo = ref.read(cattleRepositoryProvider);
  return repo.watchAllCattle().map((either) => either.fold((_) => <domain.Cattle>[], (list) => list));
});

final cattleByIdProvider = StreamProvider.family.autoDispose<domain.Cattle, String>((ref, id) {
  final repo = ref.read(cattleRepositoryProvider);
  return repo.watchCattle(id).map((either) => either.fold((f) => throw Exception(f.message), (c) => c));
});

final cattleHealthProvider = StreamProvider.family.autoDispose<List<hr.HealthRecord>, String>((ref, id) {
  final repo = ref.read(cattleRepositoryProvider);
  return repo.watchHealthRecords(id).map((either) => either.fold((_) => <hr.HealthRecord>[], (list) => list));
});

class CattleController {
  final Ref ref;

  CattleController(this.ref);

  Future<void> addCattle(domain.Cattle c) async {
    await ref.read(cattleRepositoryProvider).addCattle(c);
  }

  Future<void> updateCattle(domain.Cattle c) async {
    await ref.read(cattleRepositoryProvider).updateCattle(c);
  }

  Future<void> deleteCattle(String id) async {
    await ref.read(cattleRepositoryProvider).deleteCattle(id);
  }


  Future<String?> uploadPhoto(String cattleId, File file) async {
    try {
      final apiClient = ApiClient(); // Usa el Singleton o la instancia con token
      final response = await apiClient.uploadFile('/upload', file.path, 'image');
      
      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        final body = jsonDecode(respStr);
        return body['url'] as String?;
      }
      return null;
    } catch (e) {
      print('Error uploading photo: $e');
      return null;
    }
  }

  Future<void> addHealthRecord(String animalId, hr.HealthRecord record) async {
    await ref.read(cattleRepositoryProvider).addHealthRecord(animalId, record);
  }
}

final cattleControllerProvider = Provider((ref) => CattleController(ref));
