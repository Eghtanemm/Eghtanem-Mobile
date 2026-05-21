import 'dart:async';
import 'dart:developer';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/app_router.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/core/utilities/shred_pref.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'core/utilities/injection.dart';

bool isLoggedIn = false;
bool isOnBoardingCompleted = false;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'audio_playback',
      androidNotificationChannelName: 'القـرآن الكريم',
      androidNotificationOngoing: false,
      androidShowNotificationBadge: true,
      androidNotificationClickStartsActivity: true,
      androidNotificationIcon: 'drawable/ic_stat_music_note',
    );
    log('✓ JustAudioBackground initialized successfully');
  } catch (e) {
    log('✗ JustAudioBackground initialization failed: $e');
  }
  await setupDependencies();
  await getTokens();
  isOnBoardingCompleted =
      await SharedPrefHelper.getBool(Constants.onboarding) ?? false;

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.createRouter(
      initialLocation: isLoggedIn
          ? Routes.navigationBarView
          : isOnBoardingCompleted
              ? Routes.signIn
              : Routes.onBoarding1,
    );

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          themeMode: ThemeMode.dark,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: SessionManager.scaffoldMessengerKey,
          routerConfig: router,
          builder: (context, child) {
            return SafeArea(
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

Future<void> getTokens() async {
  final accessToken = await SecureStorage.getAccessToken();
  final refreshToken = await SecureStorage.getRefreshToken();
  final accessTokenExpiresAt =
      await SharedPrefHelper.getString(Constants.accessToken);
  final refreshTokenExpiresAt =
      await SharedPrefHelper.getString(Constants.shardRefreshToken);

  if (refreshToken == null ||
      refreshToken.isEmpty ||
      refreshTokenExpiresAt == null ||
      refreshTokenExpiresAt.isEmpty) {
    await SecureStorage.clear();
    isLoggedIn = false;
    SessionManager.isAuthenticated = false;
    return;
  }

  final now = DateTime.now();
  final refreshTokenExpireAt = DateTime.tryParse(refreshTokenExpiresAt);
  if (refreshTokenExpireAt == null) {
    await SecureStorage.clear();
    isLoggedIn = false;
    SessionManager.isAuthenticated = false;
    return;
  }

  if (now.isAfter(refreshTokenExpireAt) ||
      refreshTokenExpireAt.difference(now).inDays < 1) {
    await SecureStorage.clear();
    isLoggedIn = false;
    SessionManager.isAuthenticated = false;
    return;
  }

  final accessTokenExpireAt = DateTime.tryParse(accessTokenExpiresAt ?? '');
  final shouldRefreshAccessToken = accessToken == null ||
      accessToken.isEmpty ||
      accessTokenExpireAt == null ||
      now.isAfter(accessTokenExpireAt) ||
      accessTokenExpireAt.difference(now).inDays < 1;

  if (shouldRefreshAccessToken) {
    try {
      await AuthRepositoryImpl().refreshToken(refreshToken: refreshToken);
    } catch (e) {
      log('Failed to refresh access token: $e');
      await SecureStorage.clear();
      isLoggedIn = false;
      SessionManager.isAuthenticated = false;
      return;
    }
  }

  isLoggedIn = true;
  SessionManager.isAuthenticated = true;
}
