import 'dart:developer';

import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// App-wide Firebase Analytics wrapper. Failures are swallowed so tracking
/// never blocks a user action. No email, name, or token is sent.
class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance,
        observer = FirebaseAnalyticsObserver(
          analytics: analytics ?? FirebaseAnalytics.instance,
        ) {
    instance = this;
  }

  static AnalyticsService? instance;

  final FirebaseAnalytics _analytics;
  final FirebaseAnalyticsObserver observer;

  static const videosWatchedProperty = 'videos_watched';
  static const videosCompletedProperty = 'videos_completed';
  static const videosUploadedProperty = 'videos_uploaded';

  static const _watchedKey = 'analytics_videos_watched';
  static const _completedKey = 'analytics_videos_completed';
  static const _uploadedKey = 'analytics_videos_uploaded';

  Future<void> logAppOpen() => _guard(_analytics.logAppOpen);

  Future<void> setUser(String id) => _guard(() async {
        await _analytics.setUserId(id: id);
        await _publishCount(_watchedKey, videosWatchedProperty, id);
        await _publishCount(_completedKey, videosCompletedProperty, id);
        await _publishCount(_uploadedKey, videosUploadedProperty, id);
      });

  Future<void> clearUser() => _guard(() => _analytics.setUserId(id: null));

  Future<void> logScreen(String name) =>
      _guard(() => _analytics.logScreenView(screenName: name));

  Future<void> logLogin(String method) =>
      _guard(() => _analytics.logLogin(loginMethod: method));

  Future<void> logSignUp(String method) =>
      _guard(() => _analytics.logSignUp(signUpMethod: method));

  Future<void> logLogout() => _guard(() => _analytics.logEvent(name: 'logout'));

  Future<void> logVideoStart({
    required int videoId,
    String? title,
    String source = 'feed',
  }) =>
      _logVideo('video_start', videoId: videoId, title: title, source: source);

  Future<void> logVideoWatch({
    required int videoId,
    String? title,
    String source = 'feed',
  }) async {
    await _logVideo(
      'video_watch',
      videoId: videoId,
      title: title,
      source: source,
    );
    await _increment(_watchedKey, videosWatchedProperty);
  }

  Future<void> logVideoComplete({
    required int videoId,
    String? title,
    String source = 'feed',
  }) async {
    await _logVideo(
      'video_complete',
      videoId: videoId,
      title: title,
      source: source,
    );
    await _increment(_completedKey, videosCompletedProperty);
  }

  Future<void> logVideoUpload() async {
    await _guard(() => _analytics.logEvent(name: 'video_upload'));
    await _increment(_uploadedKey, videosUploadedProperty);
  }

  Future<void> logVideoUploadFailed() =>
      _guard(() => _analytics.logEvent(name: 'video_upload_failed'));

  Future<void> logLike(int videoId) => _guard(
        () => _analytics.logEvent(
          name: 'like_video',
          parameters: {'video_id': videoId, 'source': 'feed'},
        ),
      );

  Future<void> logShare(int videoId) => _guard(
        () => _analytics.logEvent(
          name: 'share_video',
          parameters: {'video_id': videoId, 'source': 'feed'},
        ),
      );

  Future<void> logComment(int videoId) => _guard(
        () => _analytics.logEvent(
          name: 'comment_video',
          parameters: {'video_id': videoId, 'source': 'feed'},
        ),
      );

  Future<void> logOnboardingComplete() =>
      _guard(() => _analytics.logEvent(name: 'onboarding_complete'));

  Future<void> logSurahOpen(int surahId) => _guard(
        () => _analytics.logEvent(
          name: 'surah_open',
          parameters: {'surah_id': surahId},
        ),
      );

  Future<void> _logVideo(
    String name, {
    required int videoId,
    required String source,
    String? title,
  }) {
    final parameters = <String, Object>{
      'video_id': videoId,
      'source': source,
    };
    final trimmed = title?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      parameters['video_title'] =
          trimmed.length > 100 ? trimmed.substring(0, 100) : trimmed;
    }
    return _guard(
      () => _analytics.logEvent(name: name, parameters: parameters),
    );
  }

  Future<void> _increment(String baseKey, String property) => _guard(() async {
        final scope = await _scopeId();
        final key = '${baseKey}_$scope';
        final next = await SharedPrefHelper.getInt(key) + 1;
        await SharedPrefHelper.setData(key, next);
        await _analytics.setUserProperty(name: property, value: '$next');
      });

  Future<void> _publishCount(
    String baseKey,
    String property,
    String userId,
  ) async {
    final value = await SharedPrefHelper.getInt('${baseKey}_$userId');
    await _analytics.setUserProperty(name: property, value: '$value');
  }

  Future<String> _scopeId() async {
    final id = await SharedPrefHelper.getString(Constants.userId);
    return id.isEmpty ? 'guest' : id;
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        log('Analytics failed: $error', stackTrace: stackTrace);
      }
    }
  }
}
