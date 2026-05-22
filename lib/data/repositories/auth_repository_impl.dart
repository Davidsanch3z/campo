import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart' as domain;
import '../remote/api_client.dart';
import '../sync/sync_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final _authStateController = StreamController<Either<Failure, domain.User?>>.broadcast();
  
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  AuthRepositoryImpl() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null) {
      _apiClient.setToken(token);
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final userMap = jsonDecode(userJson);
        _authStateController.add(Right(_fromMap(userMap)));
      } else {
        _authStateController.add(const Right(null));
      }
    } else {
      _authStateController.add(const Right(null));
    }
  }

  domain.User _fromMap(Map<String, dynamic> data) {
    return domain.User(
      uid: data['id'] as String? ?? data['uid'] as String? ?? '',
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
  Future<Either<Failure, void>> signIn({required String email, required String password}) async {
    try {
      final response = await _apiClient.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final userMap = data['user'];
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userKey, jsonEncode(userMap));
        

        _apiClient.setToken(token);
        final user = _fromMap(userMap);
        _authStateController.add(Right(user));
        
        // Sincronizar datos iniciales después de loguear
        SyncService().pullFromServer();
        
        return const Right(null);
      } else {
        final error = jsonDecode(response.body)['error'] ?? 'Error de autenticación';
        return Left(Failure(error));
      }
    } catch (e) {
      return Left(Failure('Error de red: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      _apiClient.setToken('');
      _authStateController.add(const Right(null));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error al cerrar sesión: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordReset(String email) async {
    // TODO: Implementar en el backend
    return Left(Failure('No implementado aún en el backend'));
  }

  @override
  Future<Either<Failure, domain.User>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return Left(Failure('No hay usuario autenticado'));
    
    return Right(_fromMap(jsonDecode(userJson)));
  }

  @override
  Stream<Either<Failure, domain.User?>> watchAuthState() {
    return _authStateController.stream;
  }
}
