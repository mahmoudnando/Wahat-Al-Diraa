import '../../data/models/user_model.dart';

abstract class UserRepository {
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUserById(int id);
  Future<UserModel> createUser(CreateUserRequest request);
  Future<void> updateUser(int id, UpdateUserRequest request);
  Future<void> toggleUserStatus(int id);
  Future<void> deleteUser(int id);
}
