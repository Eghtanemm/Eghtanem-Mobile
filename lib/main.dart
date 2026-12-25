import 'dart:async';
import 'dart:developer';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/app_router.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/services/push_notification_service.dart';
import 'package:egtanem_application/core/services/remote_config_service.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:egtanem_application/features/auth/data/services/firebase_social_auth.dart';
import 'package:egtanem_application/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:egtanem_application/core/theme/app_themes.dart';
import 'package:egtanem_application/core/theme/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/utilities/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final ImagePickerPlatform imagePicker = ImagePickerPlatform.instance;
    if (imagePicker is ImagePickerAndroid) {
      imagePicker.useAndroidPhotoPicker = true;
    }
  }
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final remoteConfig = RemoteConfigService();
  await remoteConfig.initialize();
  await setupDependencies(remoteConfig);
  await getIt<FirebaseSocialAuth>().initialize();
  final analytics = getIt<AnalyticsService>();
  await analytics.logAppOpen();
  final isLoggedIn = await restoreSession();
  if (isLoggedIn) {
    final userId = await SharedPrefHelper.getString(Constants.userId);
    if (userId.isNotEmpty) await analytics.setUser(userId);
  } else {
    await analytics.clearUser();
  }
  final isOnBoardingCompleted =
      await SharedPrefHelper.getBool(Constants.onboarding);
  // Mute, playback speed, data saver and the resume state are read
  // synchronously by the video cards, so load them before the first frame.
  await VideoPlaybackPrefs.load();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    BlocProvider(
      create: (_) => ThemeCubit(),
      child: MyApp(
        initialLocation: _initialLocation(
          isLoggedIn: isLoggedIn,
          isOnBoardingCompleted: isOnBoardingCompleted,
        ),
      ),
    ),
  );

  // After runApp so the permission prompt and network calls never delay the
  // first frame. Registers the FCM token when a session was restored.
  unawaited(getIt<PushNotificationService>().init());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.initialLocation,
  });

  final String initialLocation;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _router = AppRouter.createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    getIt<PushNotificationService>().attachRouter(_router);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'اغتنم',
              themeMode: themeMode,
              theme: AppThemes.lightTheme,
              darkTheme: AppThemes.darkTheme,
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: SessionManager.scaffoldMessengerKey,
              routerConfig: _router,
              builder: (context, child) {
                // Single place for Android/iOS system navigation inset so
                // every route clears Back/Home/Overview without per-screen
                // SafeArea. Keep top edge-to-edge for immersive video.
                return SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  bottom: true,
                  child: child ?? const SizedBox.shrink(),
                );
              },
            );
          },
        );
      },
    );
  }
}

String _initialLocation({
  required bool isLoggedIn,
  required bool isOnBoardingCompleted,
}) {
  if (isLoggedIn) return Routes.navigationBarView;
  if (isOnBoardingCompleted) return Routes.signIn;
  return Routes.onBoarding1;
}

Future<bool> restoreSession() async {
  final accessToken = await SecureStorage.getAccessToken();
  final refreshToken = await SecureStorage.getRefreshToken();
  final accessTokenExpiresAt = await _readPreferenceFallback(
    Constants.accessTokenExpiresAt,
    Constants.legacyAccessTokenExpiresAt,
  );
  final refreshTokenExpiresAt = await _readPreferenceFallback(
    Constants.refreshTokenExpiresAt,
    Constants.legacyRefreshTokenExpiresAt,
  );

  if (refreshToken == null ||
      refreshToken.isEmpty ||
      refreshTokenExpiresAt.isEmpty) {
    await SecureStorage.clear();
    SessionManager.isAuthenticated = false;
    return false;
  }

  final now = DateTime.now();
  final refreshTokenExpireAt = DateTime.tryParse(refreshTokenExpiresAt);
  if (refreshTokenExpireAt == null) {
    await SecureStorage.clear();
    SessionManager.isAuthenticated = false;
    return false;
  }

  if (_expiresWithin(refreshTokenExpireAt, now, const Duration(minutes: 5))) {
    await SecureStorage.clear();
    SessionManager.isAuthenticated = false;
    return false;
  }

  final accessTokenExpireAt = DateTime.tryParse(accessTokenExpiresAt);
  final shouldRefreshAccessToken = accessToken == null ||
      accessToken.isEmpty ||
      accessTokenExpireAt == null ||
      _expiresWithin(accessTokenExpireAt, now, const Duration(minutes: 30));

  if (shouldRefreshAccessToken) {
    try {
      await getIt<AuthRepository>().refreshToken(refreshToken: refreshToken);
    } catch (e) {
      log('Failed to refresh access token: $e');
      await SecureStorage.clear();
      SessionManager.isAuthenticated = false;
      return false;
    }
  }

  SessionManager.isAuthenticated = true;
  return true;
}

Future<String> _readPreferenceFallback(
    String primaryKey, String legacyKey) async {
  final primary = await SharedPrefHelper.getString(primaryKey);
  if (primary.isNotEmpty) return primary;
  return SharedPrefHelper.getString(legacyKey);
}

bool _expiresWithin(DateTime expiry, DateTime now, Duration threshold) {
  return !expiry.isAfter(now.add(threshold));
}
