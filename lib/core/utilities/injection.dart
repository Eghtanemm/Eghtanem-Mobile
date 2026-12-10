import 'package:dio/dio.dart';
import 'package:egtanem_application/core/services/push_notification_service.dart';
import 'package:egtanem_application/core/services/remote_config_service.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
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
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/features/auth/data/services/firebase_social_auth.dart';
import 'package:egtanem_application/features/auth/presentation/manager/social_login_cubit/social_login_cubit.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository_impl.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies(RemoteConfigService remoteConfig) async {
  getIt.registerSingleton<RemoteConfigService>(remoteConfig);
  getIt.registerLazySingleton(AnalyticsService.new);

  final dio = Dio(
    BaseOptions(
      baseUrl: RemoteConfigService.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      followRedirects: true,
      maxRedirects: 5,
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
    ),
  );

  dio.interceptors.addAll([
    NetworkLogInterceptor(),
    PostRedirectInterceptor(dio),
    AuthInterceptor(dio),
    PrettyDioLogger(
      request: true,
      requestHeader: kDebugMode,
      requestBody: kDebugMode,
      responseBody: false,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ),
  ]);

  remoteConfig.attachDio(dio);

  // Services. Retrofit paths are relative, so they follow dio.options.baseUrl
  // when Remote Config updates the origin in the same session.
  getIt.registerSingleton<AuthService>(AuthService(dio));
  getIt.registerLazySingleton(FirebaseSocialAuth.new);
  getIt.registerSingleton<VideoService>(VideoService(dio));
  getIt.registerSingleton<ApiService>(ApiService(dio));
  getIt.registerSingleton<PushNotificationService>(
    PushNotificationService(dio),
  );

  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      getIt<AuthService>(),
      getIt<FirebaseSocialAuth>(),
      getIt<AnalyticsService>(),
      getIt<PushNotificationService>(),
    ),
  );
  getIt.registerSingleton<VideoRepository>(
      VideoRepositoryImpl(getIt<VideoService>()));

  getIt
      .registerSingleton<ProfileRepo>(ProfileRepoImpl(getIt.get<ApiService>()));

  // Cubits
  getIt.registerFactory(
    () => LoginCubit(getIt<AuthRepository>(), getIt<AnalyticsService>()),
  );
  getIt.registerFactory(
    () => SocialLoginCubit(getIt<AuthRepository>(), getIt<AnalyticsService>()),
  );
  getIt.registerFactory(() => RegistrationCubit(getIt<AuthRepository>()));
  getIt.registerFactory(
    () => VerifyOtpCubit(getIt<AuthRepository>(), getIt<AnalyticsService>()),
  );
  getIt.registerFactory(() => ForgetPasswordCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => VerifyForgetOtpCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => ResetPasswordCubit(getIt<AuthRepository>()));
  getIt.registerFactory(() => VideoCubit(getIt<VideoRepository>()));
  getIt.registerFactory(
    () => NavigationCubit(getIt<AnalyticsService>()),
  );
}

/// Logs full request details so wrong hosts / double `/api` / redirects are
/// obvious in the console before any auth call leaves the device.
class NetworkLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final status = options.validateStatus(307);
      debugPrint(
        '[Dio] ${options.method} ${options.uri}\n'
        '  headers: ${options.headers}\n'
        '  body: ${options.data}\n'
        '  followRedirects: ${options.followRedirects}\n'
        '  maxRedirects: ${options.maxRedirects}\n'
        '  validateStatus(307)=$status',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final code = response.statusCode;
    if (kDebugMode && code != null && code >= 300 && code < 400) {
      debugPrint(
        '[Dio] redirect ${response.statusCode} '
        'realUri=${response.realUri} '
        'Location=${response.headers.value('location')}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final code = err.response?.statusCode;
    if (kDebugMode && code != null && code >= 300 && code < 400) {
      debugPrint(
        '[Dio] ERROR redirect ${err.response?.statusCode} '
        'uri=${err.requestOptions.uri} '
        'realUri=${err.response?.realUri} '
        'Location=${err.response?.headers.value('location')}',
      );
    }
    handler.next(err);
  }
}

/// Dart's HttpClient does not re-send a POST after a redirect. Re-issue once
/// to Location so the server http-to-https upgrade (301/302) and temporary
/// redirects (307/308) still complete.
class PostRedirectInterceptor extends Interceptor {
  PostRedirectInterceptor(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final status = response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['redirectRetried'] == true;

    if (!alreadyRetried &&
        response != null &&
        (status == 301 || status == 302 || status == 307 || status == 308)) {
      final location = response.headers.value('location');
      if (location != null && location.isNotEmpty) {
        final redirectUri = err.requestOptions.uri.resolve(location);
        if (kDebugMode) {
          debugPrint(
            '[Dio] POST redirect retry $status → $redirectUri '
            '(from ${err.requestOptions.uri})',
          );
        }
        try {
          // Put query on queryParameters only — if the absolute path already
          // contains `?…` and the map is left as-is, Dio appends duplicates.
          final pathOnly = Uri(
            scheme: redirectUri.scheme,
            userInfo: redirectUri.userInfo,
            host: redirectUri.host,
            port: redirectUri.hasPort ? redirectUri.port : null,
            path: redirectUri.path,
          ).toString();
          final retryOptions = err.requestOptions.copyWith(
            path: pathOnly,
            baseUrl: '',
            queryParameters:
                Map<String, dynamic>.from(redirectUri.queryParameters),
          )..extra['redirectRetried'] = true;
          final retryResponse = await _dio.fetch(retryOptions);
          return handler.resolve(retryResponse);
        } catch (e) {
          if (e is DioException) {
            return handler.next(e);
          }
          return handler.next(err);
        }
      }
    }

    handler.next(err);
  }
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
