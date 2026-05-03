import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/user_repository.dart';
import '../../data/models/user_model.dart';
import '../../../../core/network/api_error_parser.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<UserModel> users;
  const UserLoaded(this.users);
  @override
  List<Object?> get props => [users];
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class UserCubit extends Cubit<UserState> {
  final UserRepository _repository;

  UserCubit(this._repository) : super(UserInitial()) {
    loadUsers();
  }

  Future<void> loadUsers() async {
    try {
      emit(UserLoading());
      final users = await _repository.getUsers();
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(ApiErrorParser.parse(e)));
    }
  }

  Future<void> createUser(CreateUserRequest request) async {
    try {
      emit(UserLoading());
      await _repository.createUser(request);
      await loadUsers();
    } catch (e) {
      final message = ApiErrorParser.parse(
        e,
        statusMessages: {409: 'البريد الإلكتروني مستخدم بالفعل'},
      );
      emit(UserError(message));
      await loadUsers();
    }
  }

  Future<void> updateUser(int id, UpdateUserRequest request) async {
    try {
      emit(UserLoading());
      await _repository.updateUser(id, request);
      await loadUsers();
    } catch (e) {
      emit(UserError(ApiErrorParser.parse(e)));
      await loadUsers();
    }
  }

  Future<void> toggleUserStatus(int id) async {
    try {
      await _repository.toggleUserStatus(id);
      await loadUsers();
    } catch (e) {
      emit(UserError(ApiErrorParser.parse(e)));
    }
  }

  Future<void> deleteUser(int id) async {
    try {
      emit(UserLoading());
      await _repository.deleteUser(id);
      await loadUsers();
    } catch (e) {
      emit(UserError(ApiErrorParser.parse(e)));
      await loadUsers();
    }
  }
}
