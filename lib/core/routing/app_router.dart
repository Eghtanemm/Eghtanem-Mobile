import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/features/auth/presentation/manager/forget_password_cubit/forget_password_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/social_login_cubit/social_login_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/registration_cubit/registration_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/reset_password_cubit/reset_password_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_forget_otp_cubit/verify_forget_otp_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/manager/verify_otp_cubit/verify_otp_cubit.dart';
import 'package:egtanem_application/features/auth/presentation/screens/forgot_otp_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/forgot_password_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/login_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/otp_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/register_page.dart';
import 'package:egtanem_application/features/auth/presentation/screens/reset_password_page.dart';
import 'package:egtanem_application/features/home/presentation/navigation_cubit/navigation_cubit.dart';
import 'package:egtanem_application/features/home/presentation/screens/navigation_page.dart';
import 'package:egtanem_application/features/on_boarding/onboarding_one.dart';
import 'package:egtanem_application/features/on_boarding/onboarding_two.dart';
import 'package:egtanem_application/features/profile/presentation/screens/edit_profile_page.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({required String initialLocation}) {
    return GoRouter(
      navigatorKey: SessionManager.navigatorKey,
      observers: [getIt<AnalyticsService>().observer],
      initialLocation: initialLocation,
      redirect: (context, state) {
        final path = state.uri.path;
        final isProtected = _protectedRoutes.contains(path) ||
            path.startsWith('${Routes.watchVideo}/');

        if (isProtected && !SessionManager.isAuthenticated) {
          return Routes.signIn;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) => initialLocation,
        ),
        _route(
          Routes.navigationBarView,
          (_) => _navigationPage(),
        ),
        _route(
          Routes.legacyNavigationBarView,
          (_) => _navigationPage(),
        ),
        _route(
          '${Routes.watchVideo}/:videoId',
          (state) => _navigationPage(
            focusVideoId: int.tryParse(state.pathParameters['videoId'] ?? ''),
          ),
        ),
        _route(Routes.onBoarding1, (_) => const FirstPage()),
        _route(Routes.onBoarding2, (_) => const SecondPage()),
        _route(
          Routes.signIn,
          (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<LoginCubit>()),
              BlocProvider(create: (_) => getIt<SocialLoginCubit>()),
            ],
            child: const LoginPage(),
          ),
        ),
        _route(
          Routes.signUp,
          (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<RegistrationCubit>()),
              BlocProvider(create: (_) => getIt<SocialLoginCubit>()),
            ],
            child: const RegistrationPage(),
          ),
        ),
        _route(
          Routes.otpPage,
          (state) => BlocProvider(
            create: (_) => getIt<VerifyOtpCubit>(),
            child: OTPScreen(
              email: _stringExtra(
                state,
                queryKey: 'email',
                fallback: '',
              ),
            ),
          ),
        ),
        _route(
          Routes.forgotPassword,
          (_) => BlocProvider(
            create: (_) => getIt<ForgetPasswordCubit>(),
            child: const ForgotPassword(),
          ),
        ),
        _route(
          Routes.verifyForgetOtp,
          (state) => BlocProvider(
            create: (_) => getIt<VerifyForgetOtpCubit>(),
            child: ForgotOtpPage(
              email: _stringExtra(
                state,
                queryKey: 'email',
                fallback: '',
              ),
            ),
          ),
        ),
        _route(
          Routes.resetPassword,
          (state) {
            final args = state.extra is Map<String, String>
                ? state.extra as Map<String, String>
                : const <String, String>{};
            final email = args['email'] ??
                state.uri.queryParameters['email'] ??
                Routes.forgotPassword;
            final resetToken =
                args['resetToken'] ?? state.uri.queryParameters['resetToken'];

            if (resetToken == null || resetToken.isEmpty) {
              return BlocProvider(
                create: (_) => getIt<ForgetPasswordCubit>(),
                child: const ForgotPassword(),
              );
            }

            return BlocProvider(
              create: (_) => getIt<ResetPasswordCubit>(),
              child: ResetPasswordPage(
                email: email,
                resetToken: resetToken,
              ),
            );
          },
        ),
        _route(Routes.editProfilePage, (_) => EditProfilePage()),
      ],
    );
  }

  static const Set<String> _protectedRoutes = {
    Routes.navigationBarView,
    Routes.legacyNavigationBarView,
    Routes.editProfilePage,
  };

  static Widget _navigationPage({int? focusVideoId}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<NavigationCubit>()),
        BlocProvider(
          create: (_) =>
              getIt<VideoCubit>()..loadVideos(focusVideoId: focusVideoId),
        ),
      ],
      child: AppNavigationBar(initialVideoId: focusVideoId),
    );
  }

  static GoRoute _route(
    String path,
    Widget Function(GoRouterState state) builder,
  ) {
    return GoRoute(
      path: path,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: builder(state),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutQuad;

          final slideAnimation = animation.drive(
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve)),
          );
          final fadeAnimation =
              animation.drive(CurveTween(curve: Curves.easeIn));

          return SlideTransition(
            position: slideAnimation,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  static String _stringExtra(
    GoRouterState state, {
    required String queryKey,
    required String fallback,
  }) {
    final extra = state.extra;
    if (extra is String && extra.isNotEmpty) return extra;

    final queryValue = state.uri.queryParameters[queryKey];
    if (queryValue != null && queryValue.isNotEmpty) return queryValue;

    return fallback;
  }
}
