import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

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
  final FirebaseStorage _storage;

  CattleController(this.ref, {FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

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
    final id = const Uuid().v4();
    final ref = _storage.ref().child('cattle_photos/$cattleId/$id');
    final task = await ref.putFile(file);
    final url = await task.ref.getDownloadURL();
    return url;
  }

  Future<void> addHealthRecord(String animalId, hr.HealthRecord record) async {
    await ref.read(cattleRepositoryProvider).addHealthRecord(animalId, record);
  }
}

final cattleControllerProvider = Provider((ref) => CattleController(ref));
