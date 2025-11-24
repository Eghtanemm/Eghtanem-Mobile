import 'package:dio/dio.dart';
import 'package:egtanem_application/core/utilities/api_service.dart';
import 'package:egtanem_application/features/auth/presentation/manager/registration_cubit/registration_cubit.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo_impl.dart';
import 'package:egtanem_application/features/profile/presentation/manager/add_video_cubit/add_video_cubit.dart';
import 'package:egtanem_application/features/video/data/services/video_service.dart';
import 'package:egtanem_application/features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:egtanem_application/features/auth/data/services/auth_service.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository_impl.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

final GetIt getIt = GetIt.instance;

// Update injection.dart
setupDependencies() {
  // Dio with interceptors
  final dio = Dio()
    ..interceptors.add(PrettyDioLogger(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ))
    ..interceptors.add(AuthInterceptor()); // Keep authentication interceptor

  // Services
  getIt.registerSingleton<AuthService>(AuthService(dio));
  getIt.registerSingleton<VideoService>(VideoService(dio));
  getIt.registerSingleton<ApiService>(ApiService(dio));

  getIt.registerSingleton<VideoRepository>(
      VideoRepositoryImpl(getIt<VideoService>()));

  getIt.registerSingleton<ProfileRepoImpl>(
      ProfileRepoImpl(getIt.get<ApiService>()));

  // Cubits
  getIt.registerFactory(() => LoginCubit());
  getIt.registerFactory(() => RegistrationCubit());
  getIt.registerFactory(() => VideoCubit(getIt<VideoRepository>()));
  getIt.registerFactory(() => NavigationCubit());
  getIt.registerFactory(() => AddVideoCubit(getIt<ProfileRepoImpl>()));
}

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}
