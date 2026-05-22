import 'dart:async';
import 'dart:convert';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user.dart' as domain;
import '../remote/api_client.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiClient _apiClient = ApiClient();

  UserRepositoryImpl();

  domain.User _fromMap(Map<String, dynamic> data) {
    return domain.User(
      uid: data['id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'worker',
      position: data['position'] as String?,
      area: data['area'] as String?,
      photoUrl: data['photo_url'] as String?,
      isActive: data['is_active'] == 1 || data['is_active'] == true,
      createdAt: DateTime.tryParse(data['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  @override
  Future<Either<Failure, domain.User>> getUser(String uid) async {
    try {
      final response = await _apiClient.get('/auth/me'); // En el backend simplificado
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['user'];
        return Right(_fromMap(data));
      }
      return Left(Failure('Error al obtener usuario'));
    } catch (e) {
      return Left(Failure('Error de red: $e'));
    }
  }

  @override
  Stream<Either<Failure, domain.User>> watchUser(String uid) async* {
    // Para simplificar, devolvemos el usuario una vez
    final res = await getUser(uid);
    yield* res.fold(
      (l) => Stream.value(Left(l)),
      (r) => Stream.value(Right(r)),
    );
  }

  @override
  Future<Either<Failure, void>> createUser(domain.User user, String password) async {
    try {
      final response = await _apiClient.post('/auth/register', {
        'name': user.name,
        'email': user.email,
        'password': password,
        'role': user.role,
        'position': user.position,
        'area': user.area,
      });
      if (response.statusCode == 201) return const Right(null);
      final err = jsonDecode(response.body)['error'] ?? 'Error al crear usuario';
      return Left(Failure(err));
    } catch (e) {
      return Left(Failure('Error de red: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUser(domain.User user) async {
    // TODO: Implementar endpoint en el backend
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<domain.User>>> watchWorkers() async* {
    // TODO: Implementar endpoint para listar trabajadores
    yield const Right([]);
  }
}
