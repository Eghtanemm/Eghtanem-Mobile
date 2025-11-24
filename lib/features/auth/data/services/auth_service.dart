import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/features/auth/data/models/refresh_token_model.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'auth_service.g.dart';

@RestApi(baseUrl: ApiEndpoints.baseUrl)
abstract class AuthService {
  factory AuthService(Dio dio) = _AuthService;
 @POST("/refresh-token")
  @FormUrlEncoded()
  Future<RefreshTokenModel> refreshToken(
    @Field('refresh_token') String refreshToken,
  );

  @POST("/register")
  @FormUrlEncoded()
  Future<void> register(
    @Field('name') String name,
    @Field('email') String email,
    @Field('password') String password,
  );

  @POST("/login")
  @FormUrlEncoded()
  Future<AuthResponse> login(
    @Field('email') String email,
    @Field('password') String password,
  );

 
  @POST("/verify-otp")
  @FormUrlEncoded()
  Future<AuthResponse> verifyOtp(
    @Field('email') String email,
    @Field('otp_code') String otpCode,
  );

  @POST("/refresh-otp")
  @FormUrlEncoded()
  Future<void> refreshOTP(
    @Field('email') String email,
  );

  @POST("/forgot-password")
  @FormUrlEncoded()
  Future<void> forgotPassword (
    @Field('email') String email,
  );

  @POST("/reset-password")
  @FormUrlEncoded()
  Future<void> resetPassword (
    @Field('email') String email,
    @Field('password') String password,
    @Field('reset_token') String resetToken,
    @Field('password_confirmation') String passwordConfirmation
  );

  @POST("/verify-reset-code")
  @FormUrlEncoded()
  Future<ForgotOtpResponse> verifyResetCode (
    @Field('email') String email,
    @Field('code') String code,
  );

  @POST("/logout")
  @FormUrlEncoded()
  Future<void> logout (
    @Header('Authorization') String token,
  );
}
