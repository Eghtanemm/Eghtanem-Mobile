class ApiEndpoints {
  /// Origin only (no `/api` suffix). Defaults to the plain-HTTP production IP.
  /// Once the backend serves HTTPS, build with
  /// `--dart-define=API_BASE_URL=https://your-domain` and drop the
  /// cleartext stop-gaps in AndroidManifest/network_security_config.xml and
  /// ios/Runner/Info.plist (NSAppTransportSecurity).
  ///
  /// A trailing `/api` from older dart-defines is stripped so URLs never become
  /// `/api/api/...`.
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://185.177.73.30',
  );

  static final String baseUrl = _normalizeOrigin(_envBaseUrl);

  static String get register => '$baseUrl/api/register';
  static String get login => '$baseUrl/api/login';
  static String get logout => '$baseUrl/api/logout';
  static String get videos => '$baseUrl/api/videos';
  static String get addVideo => '$baseUrl/api/videos/upload';
  static String get myVideos => '$baseUrl/api/videos/mine';

  static String videoStream(int id) => '$baseUrl/api/videos/$id/stream';

  static String _normalizeOrigin(String url) {
    var normalized = url.trim();
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (normalized.toLowerCase().endsWith('/api')) {
      normalized = normalized.substring(0, normalized.length - 4);
    }
    return normalized;
  }
}
