import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SessionManager {
  SessionManager._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static bool isAuthenticated = false;
  static bool _isRedirectingToLogin = false;

  static Future<void> handleUnauthorized({
    String message = 'انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى',
  }) async {
    if (_isRedirectingToLogin) return;
    _isRedirectingToLogin = true;
    isAuthenticated = false;

    await SecureStorage.clear();
    await AnalyticsService.instance?.clearUser();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;
      if (context != null) {
        context.go(Routes.signIn);
      }

      scaffoldMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(message),
            ),
          ),
        );

      Future<void>.delayed(const Duration(seconds: 1), () {
        _isRedirectingToLogin = false;
      });
    });
  }
}
