import '../../../home/data/models/comment_model.dart';
import '../../../home/data/models/like_response.dart';
import '../models/video_model.dart';
import '../models/videos_response.dart';

abstract class VideoRepository {
  Future<VideosResponse> getAllVideos({int page = 1, int perPage = 10});

  Future<Video> getOneVideo(int id);

  Future<List<Comment>> getComments(int videoId);

  Future<Comment> addComment({required int videoId, required String comment});

  Future<LikeResponse> likeVideo(int videoId);

  Future<void> recordView(int videoId);
}
