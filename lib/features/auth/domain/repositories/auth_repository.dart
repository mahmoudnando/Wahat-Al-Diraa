import '../../data/models/auth_response.dart';
import '../../data/models/login_request.dart';
import '../../data/models/password_requests.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(LoginRequest request);
  Future<void> forgotPassword(ForgotPasswordRequest request);
  Future<void> resetPassword(ResetPasswordRequest request);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<String?> getSavedToken();
  Future<AuthResponse?> getSavedUserData();
}
