class ApiEndpoints {
  /// Origin only (no `/api` suffix). Defaults to the plain-HTTP production IP.
  /// Once the backend serves HTTPS, build with
  /// `--dart-define=API_BASE_URL=https://your-domain` and drop the
  /// cleartext stop-gaps in AndroidManifest/network_security_config.xml and
  /// ios/Runner/Info.plist (NSAppTransportSecurity).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://185.177.73.30',
  );

  static const String register = '$baseUrl/api/register';
  static const String login = '$baseUrl/api/login';
  static const String logout = '$baseUrl/api/logout';
  static const String videos = '$baseUrl/api/videos';
  static const String addVideo = '$baseUrl/api/videos/upload';
  static const String myVideos = '$baseUrl/api/videos/mine';

  static String videoStream(int id) => '$baseUrl/api/videos/$id/stream';
}
