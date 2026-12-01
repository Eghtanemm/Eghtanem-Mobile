import 'package:egtanem_application/core/services/remote_config_service.dart';

class ApiEndpoints {
  /// Origin only (no `/api` suffix). Comes from Firebase Remote Config
  /// (`api_base_url`), with [RemoteConfigService.defaultApiBaseUrl] until the
  /// first successful fetch. Override locally with
  /// `--dart-define=API_BASE_URL=https://your-domain`.
  ///
  /// A trailing slash or `/api` suffix is stripped so URLs never become
  /// `/api/api/...`.
  static String get baseUrl => RemoteConfigService.apiBaseUrl;

  static String get register => '$baseUrl/api/register';
  static String get login => '$baseUrl/api/login';
  static String get logout => '$baseUrl/api/logout';
  static String get videos => '$baseUrl/api/videos';
  static String get addVideo => '$baseUrl/api/videos/upload';
  static String get myVideos => '$baseUrl/api/videos/mine';

  static String videoStream(int id) => '$baseUrl/api/videos/$id/stream';
}
