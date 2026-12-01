import 'package:egtanem_application/features/auth/data/services/auth_response.dart';
import 'package:egtanem_application/features/auth/data/services/firebase_social_auth.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';

abstract class AuthRepository {
  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<AuthResponse> socialLogin({required SocialProvider provider});
  Future<AuthResponse> verifyOtp({
    required String email,
    required String otpCode,
  });
  Future<void> refreshOTP({
    required String email,
  });
  Future<void> logout();
  Future<void> forgotPassword({required String email});
  Future<ForgotOtpResponse> verifyResetCode({
    required String email,
    required String code,
  });
  Future<void> resetPassword({
    required String email,
    required String password,
    required String resetToken,
  });
  Future<void> refreshToken({required String refreshToken});
}
