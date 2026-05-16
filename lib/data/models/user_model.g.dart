// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  uid: json['uid'] as String,
  name: json['name'] as String,
  email: json['email'] as String,
  role: json['role'] as String,
  position: json['position'] as String?,
  area: json['area'] as String?,
  photoUrl: json['photoUrl'] as String?,
  isActive: json['isActive'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'uid': instance.uid,
  'name': instance.name,
  'email': instance.email,
  'role': instance.role,
  'position': instance.position,
  'area': instance.area,
  'photoUrl': instance.photoUrl,
  'isActive': instance.isActive,
  'createdAt': instance.createdAt.toIso8601String(),
};
