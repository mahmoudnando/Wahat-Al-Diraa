import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_factory.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_response.dart';
import '../models/login_request.dart';
import '../models/password_requests.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;

  AuthRepositoryImpl(this._apiClient);

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _apiClient.login(request);
    // Persist token and user data
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.jwtTokenKey, response.token);
    await prefs.setInt(AppConstants.userIdKey, response.userId);
    await prefs.setString(AppConstants.userRoleKey, response.role);
    await prefs.setString(AppConstants.userNameKey, response.fullName);
    await prefs.setString(AppConstants.userEmailKey, response.email);
    // Update Dio header immediately
    DioFactory.setToken(response.token);
    return response;
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    await _apiClient.forgotPassword(request);
  }

  @override
  Future<void> resetPassword(ResetPasswordRequest request) async {
    await _apiClient.resetPassword(request);
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.jwtTokenKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.userRoleKey);
    await prefs.remove(AppConstants.userNameKey);
    await prefs.remove(AppConstants.userEmailKey);
    DioFactory.clearToken();
  }

  @override
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.jwtTokenKey);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.jwtTokenKey);
  }

  @override
  Future<AuthResponse?> getSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.jwtTokenKey);
    if (token == null) return null;
    return AuthResponse(
      token: token,
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      userId: prefs.getInt(AppConstants.userIdKey) ?? 0,
      fullName: prefs.getString(AppConstants.userNameKey) ?? '',
      email: prefs.getString(AppConstants.userEmailKey) ?? '',
      role: prefs.getString(AppConstants.userRoleKey) ?? '',
    );
  }
}
