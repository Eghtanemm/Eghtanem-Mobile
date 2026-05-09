import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/widgets/custom_page_transition.dart';
import 'package:egtanem_application/features/auth/presentation/manager/forget_password_cubit/forget_password_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/reset_pasword_cubit/reset_pasword_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_forget_otp_cubit/verify_forget_otp_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_otp_cubit/verify_otp_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/screens/forgot_otp_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/forgot_password_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/login_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/otp_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/reset_password_page.dart';
import 'package:egtanem_application/features/hadith/presentation/screens/liked_hadith.dart';
import 'package:egtanem_application/features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'package:egtanem_application/features/home/presentation/screens/navigation_page.dart';
import 'package:egtanem_application/features/on_boarding/onboarding_one.dart';
import 'package:egtanem_application/features/on_boarding/onboarding_two.dart';
import 'package:egtanem_application/features/profile/presentation/screens/edit_profile_page.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouter {
  Route generateRoute(RouteSettings settings) {
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.navigationBarView:
        return createRoute(
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<NavigationCubit>()),
              BlocProvider(create: (_) => getIt<VideoCubit>()),
            ],
            child: const AppNavigationBar(),
          ),
        );

      case Routes.onBoarding1:
        return createRoute(const FirstPage());
      case Routes.onBoarding2:
        return createRoute(const SecondPage());

      case Routes.otpPage:
        return createRoute(BlocProvider(
            create: (context) => VerifyOtpCubit(),
            child: OTPScreen(
              email: arguments as String,
            )));

      case Routes.signIn:
        return createRoute(
          BlocProvider(
            create: (context) => getIt<LoginCubit>(),
            child: const LoginPage(),
          ),
        );
      case Routes.forgotPassword:
        return createRoute(BlocProvider(
          create: (context) => ForgetPasswordCubit(),
          child: const ForgotPassword(),
        ));
      case Routes.verifyForgetOtp:
        return createRoute(
          BlocProvider(
            create: (context) => VerifyForgetOtpCubit(),
            child: ForgotOtpPage(
              email: arguments as String,
            ),
          ),
        );
      case Routes.resetPassword:
        return createRoute(
          BlocProvider(
            create: (context) => ResetPaswordCubit(),
            child: ResetPasswordPage(
              email: (arguments as Map<String, String>)['email']!,
              resetToken: (arguments)['resetToken']!,
            ),
          ),
        );

      case Routes.editProfilePage:
        return createRoute(EditProfilePage());

      case Routes.likedHadiths:
        return createRoute(LikedHadiths());

      default:
              return createRoute(const FirstPage());

        // return MaterialPageRoute(
        //   builder: (_) => Scaffold(
        //     body: Center(
        //       child: Text(
        //           'No route defined for ${settings.name} it will be null in deployment '),
        //     ),
        //   ),
        // );
    }
  }
}
