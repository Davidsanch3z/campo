import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/entities/user.dart' as domain;
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';

/// Proveedor de instancia de repositorio de autenticación.
final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) => AuthRepositoryImpl());

/// Proveedor de instancia de user repository.
final userRepositoryProvider = Provider<UserRepositoryImpl>((ref) => UserRepositoryImpl());

/// Controlador simple para acciones de autenticación.
class AuthController {
  final Ref _ref;
  AuthController(this._ref);

  Future<Either<Failure, void>> signIn({required String email, required String password}) {
    return _ref.read(authRepositoryProvider).signIn(email: email, password: password);
  }

  Future<Either<Failure, void>> signOut() {
    return _ref.read(authRepositoryProvider).signOut();
  }

  Future<Either<Failure, void>> sendPasswordReset(String email) {
    return _ref.read(authRepositoryProvider).sendPasswordReset(email);
  }

  Future<Either<Failure, domain.User>> getCurrentUser() {
    return _ref.read(authRepositoryProvider).getCurrentUser();
  }
}

final authControllerProvider = Provider<AuthController>((ref) => AuthController(ref));

/// Stream del estado de autenticación (Either<Failure, User?>)
final authStateProvider = StreamProvider.autoDispose<Either<Failure, domain.User?>>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return repo.watchAuthState();
});
