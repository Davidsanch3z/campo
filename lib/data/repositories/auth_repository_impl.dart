import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart' as domain;

/// Implementación de AuthRepository usando Firebase Auth y Firestore.
class AuthRepositoryImpl implements AuthRepository {
  final fb_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({fb_auth.FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? fb_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<Either<Failure, void>> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return const Right(null);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(Failure(e.message ?? 'Error de autenticación', code: e.hashCode));
    } catch (e) {
      return Left(Failure('Error al iniciar sesión: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _auth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error al cerrar sesión: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(Failure(e.message ?? 'Error al enviar email de recuperación'));
    } catch (e) {
      return Left(Failure('Error desconocido: ${e.toString()}'));
    }
  }

  Future<domain.User> _userFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) async {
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
  Future<Either<Failure, domain.User>> getCurrentUser() async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser == null) return Left(Failure('No hay usuario autenticado'));
      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      if (!doc.exists) return Left(Failure('Usuario no encontrado en Firestore'));
      final user = await _userFromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);
      return Right(user);
    } catch (e) {
      return Left(Failure('Error obteniendo usuario: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, domain.User?>> watchAuthState() async* {
    await for (final fbUser in _auth.authStateChanges()) {
      if (fbUser == null) {
        yield const Right(null);
        continue;
      }
      try {
        final doc = await _firestore.collection('users').doc(fbUser.uid).get();
        if (!doc.exists) {
          yield Left(Failure('Usuario no encontrado en Firestore'));
        } else {
          final user = await _userFromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);
          yield Right(user);
        }
      } catch (e) {
        yield Left(Failure('Error leyendo usuario: ${e.toString()}'));
      }
    }
  }
}
