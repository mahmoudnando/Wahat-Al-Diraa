// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) => AuthResponse(
  token: json['token'] as String,
  expiresAt: DateTime.parse(json['expiresAt'] as String),
  userId: (json['userId'] as num).toInt(),
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  role: json['role'] as String,
);

Map<String, dynamic> _$AuthResponseToJson(AuthResponse instance) =>
    <String, dynamic>{
      'token': instance.token,
      'expiresAt': instance.expiresAt.toIso8601String(),
      'userId': instance.userId,
      'fullName': instance.fullName,
      'email': instance.email,
      'role': instance.role,
    };
