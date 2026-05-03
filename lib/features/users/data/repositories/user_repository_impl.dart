import '../../../../core/network/api_client.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiClient _apiClient;

  UserRepositoryImpl(this._apiClient);

  @override
  Future<List<UserModel>> getUsers() => _apiClient.getUsers();

  @override
  Future<UserModel> getUserById(int id) => _apiClient.getUserById(id);

  @override
  Future<UserModel> createUser(CreateUserRequest request) =>
      _apiClient.createUser(request);

  @override
  Future<void> updateUser(int id, UpdateUserRequest request) =>
      _apiClient.updateUser(id, request);

  @override
  Future<void> toggleUserStatus(int id) => _apiClient.toggleUserStatus(id);

  @override
  Future<void> deleteUser(int id) => _apiClient.deleteUser(id);
}
