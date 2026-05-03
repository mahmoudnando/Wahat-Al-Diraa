import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_factory.dart';
import '../../../../core/network/api_error_parser.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/auth_response.dart';
import '../../data/models/login_request.dart';
import '../../data/models/password_requests.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(AuthInitial()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await _repository.isLoggedIn();
    if (isLoggedIn) {
      final userData = await _repository.getSavedUserData();
      // Restore Dio token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.jwtTokenKey);
      if (token != null) DioFactory.setToken(token);
      if (userData != null) {
        emit(Authenticated(userData));
      }
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      emit(AuthLoading());
      final response = await _repository.login(
        LoginRequest(email: email, password: password),
      );
      emit(Authenticated(response));
    } catch (e) {
      final message = _parseError(e);
      emit(AuthError(message));
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      emit(AuthLoading());
      await _repository.forgotPassword(ForgotPasswordRequest(email: email));
      emit(ForgotPasswordSuccess());
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      emit(AuthLoading());
      await _repository.resetPassword(
        ResetPasswordRequest(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );
      emit(ResetPasswordSuccess());
    } catch (e) {
      emit(AuthError(_parseError(e)));
    }
  }

  Future<void> signOut() async {
    await _repository.logout();
    emit(Unauthenticated());
  }

  String _parseError(dynamic e) {
    return ApiErrorParser.parse(
      e,
      statusMessages: {
        400: 'بيانات غير صحيحة. تحقق من المدخلات.',
        401: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
        404: 'المستخدم غير موجود.',
        429: 'يرجى الانتظار قليلاً قبل المحاولة مرة أخرى.',
      },
    );
  }
}
