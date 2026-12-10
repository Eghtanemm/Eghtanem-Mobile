import 'dart:async';

import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/services/push_notification_service.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/errors/dio_error_handler.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:egtanem_application/features/auth/data/models/refresh_token_model.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/features/auth/data/services/firebase_social_auth.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';

import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService,
    this._socialAuth,
    this._analytics,
    this._push,
  );

  final AuthService _authService;
  final FirebaseSocialAuth _socialAuth;
  final AnalyticsService _analytics;
  final PushNotificationService _push;

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _authService.register(name, email, password);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authService.login(email, password);
      await _saveSession(response);
      return response;
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<AuthResponse> socialLogin({required SocialProvider provider}) async {
    final SocialSignInResult result;
    switch (provider) {
      case SocialProvider.google:
        result = await _socialAuth.signInWithGoogle();
      case SocialProvider.apple:
        result = await _socialAuth.signInWithApple();
    }

    try {
      final name = result.name?.trim() ?? '';
      final response = await _authService.socialLogin({
        'id_token': result.idToken,
        'provider': provider.apiCode,
        if (name.isNotEmpty) 'name': name,
      });
      await _saveSession(response);
      return response;
    } on DioException catch (e) {
      await _socialAuth.signOut();
      throw DioErrorHandler.fromDioException(e);
    } catch (_) {
      await _socialAuth.signOut();
      rethrow;
    }
  }

  @override
  Future<AuthResponse> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      final response = await _authService.verifyOtp(email, otpCode);
      await _saveSession(response);
      return response;
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<void> refreshOTP({required String email}) async {
    try {
      await _authService.refreshOTP(email);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _authService.forgotPassword(email);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<void> logout() async {
    final token = await SecureStorage.getAccessToken();

    try {
      if (token != null && token.isNotEmpty) {
        // Send the FCM token with logout: the access token is revoked by
        // this call, so a separate DELETE afterwards would get a 401.
        final fcmToken = await _push.currentToken();
        await _authService.logout('Bearer $token', {
          if (fcmToken != null) 'fcm_token': fcmToken,
        });
      }
    } on DioException {
      // Local logout should still complete if the server token is already gone
      // or the network request fails.
    } finally {
      SessionManager.isAuthenticated = false;
      await _socialAuth.signOut();
      await SecureStorage.clear();
      await _analytics.clearUser();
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
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<ForgotOtpResponse> verifyResetCode(
      {required String email, required String code}) async {
    try {
      return await _authService.verifyResetCode(email, code);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<void> refreshToken({required String refreshToken}) async {
    try {
      RefreshTokenModel response =
          await _authService.refreshToken(refreshToken);
      await SecureStorage.storeAccessToken(response.accessToken);
      await SharedPrefHelper.setData(
          Constants.accessTokenExpiresAt, response.accessTokenExpireAt);
      SessionManager.isAuthenticated = true;
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  Future<void> _saveSession(AuthResponse response) async {
    await SharedPrefHelper.setData(
        Constants.userId, response.user.id.toString());
    await SharedPrefHelper.setData(Constants.shardName, response.user.name);
    await SharedPrefHelper.setData(Constants.shardEmail, response.user.email);
    await SecureStorage.storeAccessToken(response.token);
    await SecureStorage.storeRefreshToken(response.refreshToken);
    await SharedPrefHelper.setData(
        Constants.refreshTokenExpiresAt, response.refreshTokenExpireAt);
    await SharedPrefHelper.setData(
        Constants.accessTokenExpiresAt, response.tokenExpireAt);
    SessionManager.isAuthenticated = true;
    await _analytics.setUser(response.user.id.toString());
    // Fire and forget: token registration must never block login.
    unawaited(_push.onLoggedIn());
  }
}
