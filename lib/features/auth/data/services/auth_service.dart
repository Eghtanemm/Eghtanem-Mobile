import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'auth_service.g.dart';

@RestApi(baseUrl:  ApiEndpoints.baseUrl)
abstract class AuthService {
  factory AuthService(Dio dio) = _AuthService;

  @POST("register")
  @FormUrlEncoded()
  Future<void> register(
    @Field('name') String name,
    @Field('email') String email,
    @Field('password') String password,
  );

  @POST("login")
  @FormUrlEncoded()
  Future<AuthResponse> login(
    @Field('email') String email,
    @Field('password') String password,
  );
  
  @POST("verify-otp")
  @FormUrlEncoded()
  Future<AuthResponse> verifyOtp (
    @Field('email') String email,
    @Field('otp_code') String otpCode,
  );

  @POST("refresh-otp")
  @FormUrlEncoded()
  Future<void> refreshOTP (
    @Field('email') String email,
  );
}
