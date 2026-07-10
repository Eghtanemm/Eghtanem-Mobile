import 'package:dio/dio.dart';
import 'package:egtanem_application/core/utilities/api_service.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:egtanem_application/features/auth/presentation/manager/forget_password_cubit/forget_password_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/registration_cubit/registration_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/reset_password_cubit/reset_password_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_forget_otp_cubit/verify_forget_otp_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_otp_cubit/verify_otp_cubit.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo_impl.dart';
import 'package:egtanem_application/features/video/data/services/video_service.dart';
import 'package:egtanem_application/features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository_impl.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

final GetIt getIt = GetIt.instance;

// Update injection.dart
Future<void> setupDependencies() async {
  // Dio with interceptors
  final dio = Dio();
  dio.interceptors.addAll([
    AuthInterceptor(dio), // Add auth interceptor FIRST
    PrettyDioLogger(
      request: true,
      requestHeader: false,
      requestBody: false,
      responseBody: false,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ),
  ]);

  // Services
  getIt.registerSingleton<AuthService>(AuthService(dio));
  getIt.registerSingleton<VideoService>(VideoService(dio));
  getIt.registerSingleton<ApiService>(ApiService(dio));

  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(getIt<AuthService>()),
  );
  getIt.registerSingleton<VideoRepository>(
      VideoRepositoryImpl(getIt<VideoService>()));

  getIt.registerSingleton<ProfileRepo>(
      ProfileRepoImpl(getIt.get<ApiService>()));

  // Cubits
  getIt.registerFactory(() => LoginCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => RegistrationCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => VerifyOtpCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => ForgetPasswordCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => VerifyForgetOtpCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => ResetPasswordCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => VideoCubit(getIt<VideoRepository>()));
  getIt.registerFactory(() => NavigationCubit());
}

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio);

  final Dio _dio;

  /// Coalesces concurrent 401s into a single refresh call instead of firing
  /// one refresh request per failed request.
  Future<String?>? _refreshFuture;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.getAccessToken();
    options.headers['Accept'] = 'application/json';
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final alreadyRetried = options.extra['retriedAfterRefresh'] == true;

    if (err.response?.statusCode == 401 &&
        !_isHandledByAuthScreen(options) &&
        !alreadyRetried) {
      final newAccessToken = await _refreshAccessToken();
      if (newAccessToken != null) {
        try {
          final retryOptions = options
            ..extra['retriedAfterRefresh'] = true
            ..headers['Authorization'] = 'Bearer $newAccessToken';
          final response = await _dio.fetch(retryOptions);
          return handler.resolve(response);
        } catch (_) {
          // Retry failed too — fall through to the unauthorized handling
          // below instead of surfacing this secondary error.
        }
      }

      await SessionManager.handleUnauthorized();
    }

    super.onError(err, handler);
  }

  /// Refreshes the access token using the stored refresh token, previously
  /// only ever done once at app startup — any 401 mid-session immediately
  /// logged the user out even with a perfectly valid refresh token.
  Future<String?> _refreshAccessToken() {
    return _refreshFuture ??= _performRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<String?> _performRefresh() async {
    try {
      final refreshToken = await SecureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;

      await getIt<AuthRepository>().refreshToken(refreshToken: refreshToken);
      return await SecureStorage.getAccessToken();
    } catch (_) {
      return null;
    }
  }

  bool _isHandledByAuthScreen(RequestOptions options) {
    final path = options.uri.path;
    const authPaths = [
      '/login',
      '/register',
      '/verify-otp',
      '/refresh-otp',
      '/forgot-password',
      '/verify-reset-code',
      '/reset-password',
      '/refresh-token',
    ];

    return authPaths.any(path.endsWith);
  }
}
