class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://185.177.73.30/api',
  );

  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String videos = '$baseUrl/videos';
  static const String addVideo = '$baseUrl/videos/upload';
  static const String myVideos = '$baseUrl/videos/mine';

  static String videoDetails(int id) => '$baseUrl/videos/$id';
  static String videoComments(int id) => '$baseUrl/videos/$id/comments';
  static String videoLikes(int id) => '$baseUrl/videos/$id/like';
  static String videoStream(int id) => '$baseUrl/videos/$id/stream';
}
