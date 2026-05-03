import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

// Matches UserResponseDto from backend
@JsonSerializable()
class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role;
  final bool isActive;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}

// Matches UserRequestDto — for POST /api/Users
@JsonSerializable()
class CreateUserRequest {
  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;
  final int role; // 0=Owner, 1=Admin

  const CreateUserRequest({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.role,
  });

  factory CreateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUserRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserRequestToJson(this);
}

// For PUT /api/Users/{id}
@JsonSerializable()
class UpdateUserRequest {
  final String fullName;
  final String email;
  final String phoneNumber;
  final int role;
  final String password;

  const UpdateUserRequest({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.password,
  });

  factory UpdateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserRequestToJson(this);
}
