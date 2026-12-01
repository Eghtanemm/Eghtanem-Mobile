import 'package:dio/dio.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/auth/data/services/firebase_social_auth.dart';
import 'package:egtanem_application/features/auth/presentation/manager/social_login_cubit/social_login_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SocialLoginCubit extends Cubit<SocialLoginState> {
  SocialLoginCubit(this._authRepository, this._analytics)
      : super(SocialLoginInitial());

  final AuthRepository _authRepository;
  final AnalyticsService _analytics;

  Future<void> signInWithGoogle() => _signIn(SocialProvider.google);

  Future<void> signInWithApple() => _signIn(SocialProvider.apple);

  Future<void> _signIn(SocialProvider provider) async {
    emit(SocialLoginLoading());
    try {
      await _authRepository.socialLogin(provider: provider);
      await _analytics.logLogin(
        provider == SocialProvider.google ? 'google' : 'apple',
      );
      emit(SocialLoginSuccess());
    } on SocialSignInCancelled {
      emit(SocialLoginInitial());
    } catch (error) {
      emit(SocialLoginError(_messageFor(error, provider)));
    }
  }

  String _messageFor(Object error, SocialProvider provider) {
    if (error is AppException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    if (error is DioException && error.response?.data is Map) {
      final message = error.response?.data['message'];
      if (message is List && message.isNotEmpty) {
        return message.join('\n');
      }
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    if (error is FirebaseAuthException) {
      if (error.code == 'operation-not-allowed' &&
          provider == SocialProvider.apple) {
        return 'تسجيل الدخول بآبل غير مفعّل بعد. محتاج بيانات Apple Developer.';
      }
      if (error.code == 'network-request-failed') {
        return 'تعذر الاتصال. تحقق من الإنترنت ثم حاول مرة أخرى.';
      }
    }
    if (error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.clientConfigurationError) {
      return 'إعداد تسجيل الدخول بجوجل غير مكتمل على هذا الجهاز.';
    }
    return provider == SocialProvider.apple
        ? 'تعذر تسجيل الدخول باستخدام آبل'
        : 'تعذر تسجيل الدخول باستخدام جوجل';
  }
}
