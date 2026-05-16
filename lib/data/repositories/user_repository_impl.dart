import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user.dart' as domain;

/// Implementación de UserRepository usando Firestore y Firebase Auth.
class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore _firestore;
  final fb_auth.FirebaseAuth _auth;

  UserRepositoryImpl({FirebaseFirestore? firestore, fb_auth.FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? fb_auth.FirebaseAuth.instance;

  domain.User _userFromDocSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return domain.User(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'worker',
      position: data['position'] as String?,
      area: data['area'] as String?,
      photoUrl: data['photoUrl'] as String?,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  @override
  Future<Either<Failure, domain.User>> getUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return Left(Failure('Usuario no encontrado'));
      return Right(_userFromDocSnapshot(doc as DocumentSnapshot<Map<String, dynamic>>));
    } catch (e) {
      return Left(Failure('Error obteniendo usuario: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, domain.User>> watchUser(String uid) async* {
    await for (final snap in _firestore.collection('users').doc(uid).snapshots()) {
      try {
        if (!snap.exists) {
          yield Left(Failure('Usuario no encontrado'));
        } else {
          yield Right(_userFromDocSnapshot(snap as DocumentSnapshot<Map<String, dynamic>>));
        }
      } catch (e) {
        yield Left(Failure('Error en watchUser: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, void>> createUser(domain.User user, String password) async {
    try {
      // Crear cuenta en Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(email: user.email, password: password);
      final uid = credential.user?.uid ?? user.uid;

      final data = {
        'name': user.name,
        'email': user.email,
        'role': user.role,
        'position': user.position,
        'area': user.area,
        'photoUrl': user.photoUrl,
        'isActive': user.isActive,
        'createdAt': user.createdAt,
      };

      await _firestore.collection('users').doc(uid).set(data);
      return const Right(null);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(Failure(e.message ?? 'Error creando usuario'));
    } catch (e) {
      return Left(Failure('Error creando usuario: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUser(domain.User user) async {
    try {
      final data = {
        'name': user.name,
        'email': user.email,
        'role': user.role,
        'position': user.position,
        'area': user.area,
        'photoUrl': user.photoUrl,
        'isActive': user.isActive,
      };
      await _firestore.collection('users').doc(user.uid).update(data);
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando usuario: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, List<domain.User>>> watchWorkers() async* {
    await for (final snap in _firestore.collection('users').where('role', isEqualTo: 'worker').snapshots()) {
      try {
        final list = snap.docs.map((d) => _userFromDocSnapshot(d as DocumentSnapshot<Map<String, dynamic>>)).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error en watchWorkers: ${e.toString()}'));
      }
    }
  }
}
