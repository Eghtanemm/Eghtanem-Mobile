import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/core/utilities/shred_pref.dart';
import 'package:egtanem_application/features/auth/data/models/refresh_token_model.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';
import 'package:egtanem_application/core/utilities/injection.dart';

import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService = getIt<AuthService>();

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _authService.register(name, email, password);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authService.login(email, password);
      await SharedPrefHelper.setData(Constants.shardName, response.user.name);
      await SharedPrefHelper.setData(Constants.shardEmail, response.user.email);
      await SecureStorage.storeAccessToken(response.token);
      await SecureStorage.storeRefreshToken(response.refreshToken);
      await SharedPrefHelper.setData(
          Constants.shardRefreshToken, response.refreshTokenExpireAt);
      await SharedPrefHelper.setData(
          Constants.accessToken, response.tokenExpireAt);
      SessionManager.isAuthenticated = true;
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  dynamic _handleDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final errorData = _errorData(e.response?.data);

    if (statusCode == 422) {
      final errors = errorData?['errors'] ?? 'Validation error';
      if (errors is Map<String, dynamic>) {
        throw ValidationException(errors);
      }
      throw ValidationException(null, errors.toString());
    }

    final message = errorData?['message'] ?? 'Failed to connect to server';

    if (statusCode == 401) {
      throw UnauthorizedException(message);
    }

    throw ServerException(
      message: message,
      statusCode: statusCode,
      dioException: e,
    );
  }

  Map<String, dynamic>? _errorData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  @override
  Future<AuthResponse> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      final response = await _authService.verifyOtp(email, otpCode);
      await SharedPrefHelper.setData(Constants.shardName, response.user.name);
      await SharedPrefHelper.setData(Constants.shardEmail, response.user.email);
      await SecureStorage.storeAccessToken(response.token);
      await SecureStorage.storeRefreshToken(response.refreshToken);
      await SharedPrefHelper.setData(
          Constants.shardRefreshToken, response.refreshTokenExpireAt);
      await SharedPrefHelper.setData(
          Constants.accessToken, response.tokenExpireAt);
      SessionManager.isAuthenticated = true;
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> refreshOTP({required String email}) async {
    try {
      await _authService.refreshOTP(email);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _authService.forgotPassword(email);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> logout() async {
    final token = await SecureStorage.getAccessToken();

    try {
      if (token != null && token.isNotEmpty) {
        await _authService.logout('Bearer $token');
      }
    } on DioException {
      // Local logout should still complete if the server token is already gone
      // or the network request fails.
    } finally {
      SessionManager.isAuthenticated = false;
      await SecureStorage.clear();
    }
  }

  @override
  Future<void> resetPassword(
      {required String email,
      required String password,
      required String resetToken}) async {
    try {
      await _authService.resetPassword(email, password, resetToken, password);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<ForgotOtpResponse> verifyResetCode(
      {required String email, required String code}) async {
    try {
      return await _authService.verifyResetCode(email, code);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<void> refreshToken({required String refreshToken}) async {
    try {
      RefreshTokenModel response =
          await _authService.refreshToken(refreshToken);
      await SecureStorage.storeAccessToken(response.accessToken);
      await SharedPrefHelper.setData(
          Constants.accessToken, response.accessTokenExpireAt);
      SessionManager.isAuthenticated = true;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
}
