import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/injection.dart';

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
      SharedPrefHelper.setData(Constants.shardName, response.user.name);
      SharedPrefHelper.setData(Constants.shardEmail, response.user.email);
      await SecureStorage.storeToken(response.token);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  dynamic _handleDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final errorData = e.response?.data as Map<String, dynamic>?;

    if (statusCode == 422) {
      final errors = errorData?['errors'] ?? 'Validation error';
      throw ValidationException(errors);
    }

  @override
  Future<AuthResponse> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
       final response = await _authService.verifyOtp(email, otpCode);
       await SecureStorage.storeToken(response.token);
    return response;
     
      
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
}
