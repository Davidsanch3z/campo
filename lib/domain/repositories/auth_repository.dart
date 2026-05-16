import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> signIn({required String email, required String password});
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> sendPasswordReset(String email);
  Future<Either<Failure, User>> getCurrentUser();
  Stream<Either<Failure, User?>> watchAuthState();
}
