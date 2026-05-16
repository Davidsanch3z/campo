import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/user.dart';

abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String uid);
  Stream<Either<Failure, User>> watchUser(String uid);
  Future<Either<Failure, void>> createUser(User user, String password);
  Future<Either<Failure, void>> updateUser(User user);
  Stream<Either<Failure, List<User>>> watchWorkers();
}
