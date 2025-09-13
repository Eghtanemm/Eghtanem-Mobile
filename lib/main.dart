import 'dart:async';
import 'dart:developer';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/shred_pref_helper.dart';
import 'package:egtanem_application/features/on_boarding/onboarding_one.dart';
import 'package:egtanem_application/core/widgets/custom_page_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'features/auth/presentation/cubit/login_cubit.dart';
import 'features/auth/presentation/screens/login_page.dart';
import 'features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'features/home/presentation/screens/navigation_page.dart';
import 'features/on_boarding/onboarding_two.dart';
import 'features/video/presentation/cubit/video_cubit.dart';
import 'injection.dart';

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

  isLoggedIn = await SecureStorage.getToken() != null;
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
          debugShowCheckedModeBanner: false,
          initialRoute: isLoggedIn
              ? "/page_4"
              : isOnBoardingCompleted
                  ? "/page_three"
                  : "/page_one",
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case "/page_one":
                return createRoute(const FirstPage());
              case "/page_two":
                return createRoute(const SecondPage());
              case "/page_three":
                return createRoute(
                  BlocProvider(
                    create: (context) => getIt<LoginCubit>(),
                    child: const LoginPage(),
                  ),
                );
              case "/page_4":
                return createRoute(
                  MultiBlocProvider(
                    providers: [
                      BlocProvider(create: (_) => getIt<NavigationCubit>()),
                      BlocProvider(create: (_) => getIt<VideoCubit>()),
                    ],
                    child: const AppNavigationBar(),
                  ),
                );
              default:
                return createRoute(const FirstPage());
            }
          },
        );
      },
    );
  }
}
