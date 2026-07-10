class ApiEndpoints {
  /// Defaults to the plain-HTTP production IP for backward compatibility.
  /// Once the backend serves HTTPS, build with
  /// `--dart-define=API_BASE_URL=https://your-domain/api` and drop the
  /// cleartext stop-gaps in AndroidManifest/network_security_config.xml and
  /// ios/Runner/Info.plist (NSAppTransportSecurity).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://185.177.73.30/api',
  );

  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String videos = '$baseUrl/videos';
  static const String addVideo = '$baseUrl/videos/upload';
  static const String myVideos = '$baseUrl/videos/mine';

  static String videoStream(int id) => '$baseUrl/videos/$id/stream';
}
