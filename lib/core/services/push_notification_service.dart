import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

/// FCM integration: topic subscription, token registration with the backend
/// (`/api/fcm-tokens`) and notification display/tap handling.
///
/// Nothing here may block login or startup: every network call is
/// fire-and-forget and is retried on the next launch.
class PushNotificationService {
  PushNotificationService(this._dio);

  final Dio _dio;
  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  static const allUsersTopic = 'all_users';
  static const _channel = AndroidNotificationChannel(
    'general', // Must match default_notification_channel_id in the manifest.
    'General',
    importance: Importance.high,
  );

  GoRouter? _router;
  Map<String, dynamic>? _pendingOpen;
  bool _initialized = false;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  /// Call once at startup, after Firebase.initializeApp() and session restore.
  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      await _initLocalNotifications();

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data));
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _open(initial.data);

      // getToken/onTokenRefresh are deprecated in firebase_messaging 17 in
      // favour of register()/onRegistered, which yield a Firebase
      // Installation ID. The backend sends to FCM registration tokens, so
      // keep these until the backend supports FIDs.
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen((token) {
        if (SessionManager.isAuthenticated) _register(token);
      });

      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      // iOS: show notifications while the app is in the foreground.
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      await _subscribeToAllUsersOnce();
      if (SessionManager.isAuthenticated) await registerCurrentToken();
    } catch (e, st) {
      log('Push init failed: $e', stackTrace: st);
    }
  }

  /// Lets notification taps navigate. Taps that arrive before this is called
  /// (e.g. the one that launched the app) are replayed here.
  void attachRouter(GoRouter router) {
    _router = router;
    final pending = _pendingOpen;
    _pendingOpen = null;
    if (pending != null) _open(pending);
  }

  /// Call after every successful login, OTP verification or social login.
  Future<void> onLoggedIn() => registerCurrentToken();

  Future<void> registerCurrentToken() async {
    final token = await currentToken();
    if (token != null) await _register(token);
  }

  /// The current FCM token, or null if the device has none (permission
  /// denied, no APNs token yet, offline...). Never throws.
  Future<String?> currentToken() async {
    if (kIsWeb) return null;
    try {
      if (_isIOS && await _messaging.getAPNSToken() == null) return null;
      // See the onTokenRefresh note in init().
      // ignore: deprecated_member_use
      return await _messaging.getToken().timeout(const Duration(seconds: 5));
    } catch (e) {
      log('FCM getToken failed: $e');
      return null;
    }
  }

  Future<void> _register(String token) async {
    try {
      await _dio.post('/api/fcm-tokens', data: {
        'token': token,
        'device_id': await _deviceId(),
        'device_type': _isIOS ? 'ios' : 'android',
      });
    } catch (e) {
      // Never block the user. Retried on next app start.
      log('FCM token registration failed: $e');
    }
  }

  /// Topics are per installation, so subscribe once and keep it after logout.
  Future<void> _subscribeToAllUsersOnce() async {
    if (await SharedPrefHelper.getBool(Constants.subscribedAllUsersTopic)) {
      return;
    }
    try {
      // iOS rejects topic calls until APNs has issued a token.
      if (_isIOS && await _messaging.getAPNSToken() == null) return;
      await _messaging.subscribeToTopic(allUsersTopic);
      await SharedPrefHelper.setData(Constants.subscribedAllUsersTopic, true);
    } catch (e) {
      log('Subscribe to $allUsersTopic failed: $e');
    }
  }

  /// Stable per installation; a reinstall gets a new one (and a new token).
  static Future<String> _deviceId() async {
    var id = await SharedPrefHelper.getString(Constants.deviceId);
    if (id.isEmpty) {
      id = const Uuid().v4();
      await SharedPrefHelper.setData(Constants.deviceId, id);
    }
    return id;
  }

  Future<void> _initLocalNotifications() async {
    // Only Android needs local notifications (FCM shows nothing in the
    // foreground there). iOS uses the presentation options instead, and
    // initializing the plugin there would compete for the notification
    // delegate with firebase_messaging.
    if (!_isAndroid) return;

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _open(_decodePayload(response.payload)),
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // App killed after a foreground notification was shown, then tapped.
    final launch = await _localNotifications.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _open(_decodePayload(launch!.notificationResponse?.payload));
    }
  }

  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null || !_isAndroid) return;
    final id = (message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}')
            .hashCode &
        0x7fffffff;
    _localNotifications.show(
      id: id,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  static Map<String, dynamic> _decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) return const {};
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  /// Deep-link convention agreed with the admin team (`data.screen`).
  /// All values are strings. Unknown screens just open the app.
  void _open(Map<String, dynamic> data) {
    final router = _router;
    if (router == null) {
      _pendingOpen = data;
      return;
    }

    switch (data['screen']) {
      case 'video':
        final id = int.tryParse('${data['video_id'] ?? ''}');
        if (id != null) router.go('${Routes.watchVideo}/$id');
      // lesson / subject / podcast / notifications have no screen in the
      // app yet: stay where the app opened (home).
      default:
        break;
    }
  }
}
