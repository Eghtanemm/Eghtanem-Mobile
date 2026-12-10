import 'package:dio/dio.dart';
import 'package:egtanem_application/features/auth/data/models/refresh_token_model.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'auth_service.g.dart';

@RestApi()
abstract class AuthService {
  factory AuthService(Dio dio, {String? baseUrl}) = _AuthService;
  @POST("/api/refresh-token")
  @FormUrlEncoded()
  Future<RefreshTokenModel> refreshToken(
    @Field('refresh_token') String refreshToken,
  );

  @POST("/api/register")
  @FormUrlEncoded()
  Future<void> register(
    @Field('name') String name,
    @Field('email') String email,
    @Field('password') String password,
  );

  @POST("/api/login")
  @FormUrlEncoded()
  Future<AuthResponse> login(
    @Field('email') String email,
    @Field('password') String password,
  );

  /// JSON body: `id_token` (Firebase ID token), `provider` (1 = Google,
  /// 2 = Apple) and optional `name` (Apple only sends it on first sign-in).
  @POST("/api/auth/social")
  Future<AuthResponse> socialLogin(@Body() Map<String, dynamic> body);

  @POST("/api/verify-otp")
  @FormUrlEncoded()
  Future<AuthResponse> verifyOtp(
    @Field('email') String email,
    @Field('otp_code') String otpCode,
  );

  @POST("/api/refresh-otp")
  @FormUrlEncoded()
  Future<void> refreshOTP(
    @Field('email') String email,
  );

  @POST("/api/forgot-password")
  @FormUrlEncoded()
  Future<void> forgotPassword(
    @Field('email') String email,
  );

  @POST("/api/reset-password")
  @FormUrlEncoded()
  Future<void> resetPassword(
    @Field('email') String email,
    @Field('password') String password,
    @Field('reset_token') String resetToken,
    @Field('password_confirmation') String passwordConfirmation,
  );

  @POST("/api/verify-reset-code")
  @FormUrlEncoded()
  Future<ForgotOtpResponse> verifyResetCode(
    @Field('email') String email,
    @Field('code') String code,
  );

  /// Optional body `fcm_token`: removes this device's push token in the same
  /// request (must be sent here, the access token is revoked afterwards).
  @POST("/api/logout")
  Future<void> logout(
    @Header('Authorization') String token,
    @Body() Map<String, dynamic> body,
  );
}
