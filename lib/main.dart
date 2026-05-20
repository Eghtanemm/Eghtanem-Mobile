import 'dart:async';
import 'dart:developer';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/app_router.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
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
  getTokens();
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
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          themeMode: ThemeMode.dark,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return SafeArea(
              child: child ?? const SizedBox.shrink(),
            );
          },
          initialRoute: isLoggedIn
              ? Routes.navigationBarView
              : isOnBoardingCompleted
                  ? Routes.signIn
                  : Routes.onBoarding1,
          onGenerateRoute: AppRouter().generateRoute,
        );
      },
    );
  }
}

getTokens() async {
  String? access_token =
      await SharedPrefHelper.getString(Constants.accessToken);
  String? refresh_token =
      await SharedPrefHelper.getString(Constants.shardRefreshToken);
  if (access_token == null ||
      refresh_token == null ||
      access_token.isEmpty ||
      refresh_token.isEmpty) {
    isLoggedIn = false;
    return;
  }
  DateTime now = DateTime.now();
  DateTime accessTokenExpireAt = DateTime.parse(access_token);
  DateTime refreshTokenExpireAt = DateTime.parse(refresh_token);

  if (now.isAfter(refreshTokenExpireAt) ||
      refreshTokenExpireAt.difference(now).inDays < 1) {
    log('logout');
    log('${refreshTokenExpireAt.difference(now).inDays}');
    await SecureStorage.clear();
    isLoggedIn = false;
    return;
  }
  if (now.isAfter(accessTokenExpireAt) ||
      accessTokenExpireAt.difference(now).inDays < 1) {
    log('refresh token');

    await AuthRepositoryImpl().refreshToken(refreshToken: refresh_token);
  }
  isLoggedIn = true;
}
