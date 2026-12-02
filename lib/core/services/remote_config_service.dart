import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:egtanem_application/core/config/flavor_config.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Reads the API origin from Firebase Remote Config.
///
/// [apiBaseUrl] is the value the rest of the app should use. A compile-time
/// `--dart-define=API_BASE_URL=...` wins over the remote value so local
/// experiments stay possible. Otherwise the last activated remote value is
/// used, falling back to [defaultApiBaseUrl].
class RemoteConfigService {
  RemoteConfigService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  static const String apiBaseUrlKey = 'api_base_url';
  static const String defaultApiBaseUrl = 'https://eghtanem.com/';

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String _origin = normalizeOrigin(defaultApiBaseUrl);

  final FirebaseRemoteConfig _remoteConfig;
  Dio? _dio;
  StreamSubscription<RemoteConfigUpdate>? _updates;

  /// Origin with no trailing slash and no `/api` suffix.
  ///
  /// Priority: `--dart-define=API_BASE_URL` > flavor's fixed URL (test) >
  /// Remote Config / default (prod).
  static String get apiBaseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return _validOrigin(_envBaseUrl) ?? _origin;
    }
    final flavorUrl = FlavorConfig.fixedBaseUrl;
    if (flavorUrl != null) {
      return _validOrigin(flavorUrl) ?? _origin;
    }
    return _origin;
  }

  /// Applies in-app defaults, activates the last fetched template, then
  /// fetches the latest value. A failed fetch keeps the activated or default
  /// origin so startup still works offline.
  Future<void> initialize() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval:
            kDebugMode ? Duration.zero : const Duration(hours: 1),
      ),
    );
    await _remoteConfig.setDefaults(const {
      apiBaseUrlKey: defaultApiBaseUrl,
    });

    try {
      await _remoteConfig.activate();
      _publish(_remoteConfig.getString(apiBaseUrlKey));
    } catch (error, stackTrace) {
      log(
        'Remote Config activate failed; using $apiBaseUrl',
        name: 'RemoteConfig',
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      await _remoteConfig
          .fetchAndActivate()
          .timeout(const Duration(seconds: 8));
      _publish(_remoteConfig.getString(apiBaseUrlKey));
    } catch (error, stackTrace) {
      log(
        'Remote Config fetch failed; using $apiBaseUrl',
        name: 'RemoteConfig',
        error: error,
        stackTrace: stackTrace,
      );
    }

    _updates ??= _remoteConfig.onConfigUpdated.listen(
      (event) async {
        try {
          await _remoteConfig.activate();
          _publish(_remoteConfig.getString(apiBaseUrlKey));
        } catch (error, stackTrace) {
          log(
            'Remote Config realtime activate failed',
            name: 'RemoteConfig',
            error: error,
            stackTrace: stackTrace,
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        log(
          'Remote Config update stream failed',
          name: 'RemoteConfig',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  /// Keeps Dio on the resolved origin, including later realtime updates.
  void attachDio(Dio dio) {
    _dio = dio;
    dio.options.baseUrl = apiBaseUrl;
  }

  void _publish(String raw) {
    final next = _validOrigin(raw);
    if (next == null) {
      log(
        'Ignoring invalid $apiBaseUrlKey value: $raw',
        name: 'RemoteConfig',
      );
      return;
    }
    _origin = next;
    final resolved = apiBaseUrl;
    final dio = _dio;
    if (dio != null && dio.options.baseUrl != resolved) {
      dio.options.baseUrl = resolved;
      log('API base URL updated to $resolved', name: 'RemoteConfig');
    }
  }

  static String? _validOrigin(String raw) {
    final normalized = normalizeOrigin(raw);
    if (normalized.isEmpty) return null;
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    // Public hosts are https-only: plain http gets a 301 that drops the auth
    // header and costs a round trip. Local/dev hosts keep http.
    if (uri.scheme == 'http' && !_isLocalHost(uri.host)) {
      return normalized.replaceFirst(
          RegExp('^http://', caseSensitive: false), 'https://');
    }
    return normalized;
  }

  static bool _isLocalHost(String host) =>
      host == 'localhost' ||
      host == '10.0.2.2' ||
      host.startsWith('127.') ||
      host.startsWith('192.168.') ||
      host.startsWith('10.') ||
      host.endsWith('.local');

  static String normalizeOrigin(String url) {
    var normalized = url.trim();
    final lower = normalized.toLowerCase();
    if (normalized.isNotEmpty &&
        !lower.startsWith('http://') &&
        !lower.startsWith('https://')) {
      normalized = 'http://$normalized';
    }
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (normalized.toLowerCase().endsWith('/api')) {
      normalized = normalized.substring(0, normalized.length - 4);
    }
    return normalized;
  }
}
