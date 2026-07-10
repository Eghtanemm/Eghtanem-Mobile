import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

// Update cache manager with auth-aware URL key
//
// Previously capped at 10 objects / 20 minutes, which meant a normal
// scrolling session kept evicting and re-downloading videos the user had
// just watched. Raised to keep a reasonable session's worth of videos
// around without needing to re-fetch them every few minutes.
final customVideoCacheManager = CacheManager(Config(
  'authVideoCache',
  stalePeriod: const Duration(days: 3),
  maxNrOfCacheObjects: 50,
  fileService: AuthAwareHttpFileService(), // Custom file service
));

class AuthAwareHttpFileService extends HttpFileService {
  @override
  Future<FileServiceResponse> get(String url,
      {Map<String, String>? headers}) async {
    final token = await SecureStorage.getAccessToken();
    final videoId = int.tryParse(url);
    if (videoId == null) {
      return super.get(url, headers: {
        ...?headers,
        if (token != null) 'Authorization': 'Bearer $token',
      });
    }
    return super.get(ApiEndpoints.videoStream(videoId), headers: {
      ...?headers,
      if (token != null) 'Authorization': 'Bearer $token',
    });
  }
}
