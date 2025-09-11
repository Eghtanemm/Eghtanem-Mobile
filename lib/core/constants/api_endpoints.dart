class ApiEndpoints {
  static const String baseUrl = 'https://eghtanem.testworks.top/public/api/';

  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String videos = '$baseUrl/videos';
  
  static String videoDetails(int id) => '$baseUrl/videos/$id';
  static String videoComments(int id) => '$baseUrl/videos/$id/comments';
  static String videoLikes(int id) => '$baseUrl/videos/$id/like';
}
