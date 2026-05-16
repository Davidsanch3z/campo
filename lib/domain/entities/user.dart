import '../../data/models/user_model.dart';

/// Entidad de dominio para usuario.
class User {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? position;
  final String? area;
  final String? photoUrl;
  final bool isActive;
  final DateTime createdAt;

  const User({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.position,
    this.area,
    this.photoUrl,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromModel(UserModel m) => User(
        uid: m.uid,
        name: m.name,
        email: m.email,
        role: m.role,
        position: m.position,
        area: m.area,
        photoUrl: m.photoUrl,
        isActive: m.isActive,
        createdAt: m.createdAt,
      );
}
